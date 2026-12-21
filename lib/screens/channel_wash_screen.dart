import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart';
import '../helpers/snack_bar_builder.dart';
import '../l10n/l10n.dart';
import '../models/channel.dart';
import '../services/scope_rules.dart';
import '../storage/region_store.dart';
import '../utils/app_logger.dart';
import '../widgets/mesh_ui.dart';
import 'location_picker_screen.dart';
import 'region_management_screen.dart';

Future<void> pushChannelWashScreen(BuildContext context) {
  return Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (context) => const ChannelWashScreen()),
  );
}

/// Checks the radio's hashtag channels and the app's channel regions against
/// the MeshNO rules for a place, and fixes what the user selects.
class ChannelWashScreen extends StatefulWidget {
  const ChannelWashScreen({super.key});

  @override
  State<ChannelWashScreen> createState() => _ChannelWashScreenState();
}

class _ChannelWashScreenState extends State<ChannelWashScreen> {
  static const double _maxPlaceKm = 50;

  ScopeRules? _rules;
  Object? _loadError;
  ScopePlace? _place;
  double? _placeKm;
  bool _busy = false;

  /// The app's saved region list. Read once and again after the user may
  /// have changed it (Fetch regions, a fix), not in every build: the
  /// connector notifies often while it syncs.
  List<Region> _known = RegionStore().loadRegions();

  /// The user's ticks, by [_keyOf]; items not in the map use [_defaultOn].
  final Map<String, bool> _choice = {};

  @override
  void initState() {
    super.initState();
    ScopeRules.load().then(
      (rules) {
        if (!mounted) return;
        setState(() => _rules = rules);
        _useNodePosition(quiet: true);
      },
      onError: (Object e) {
        appLogger.warn('Scope rules: $e', tag: 'ChannelCheck');
        if (mounted) setState(() => _loadError = e);
      },
    );
  }

  String _keyOf(WashItem item) => '${item.channel.name}|${item.slot}';

  bool _defaultOn(WashItem item, List<Region> known) {
    if (item.state == WashState.ok) return false;
    if (!known.contains(item.channel.scope)) return false;
    // A neighbour channel that is not on the radio is a suggestion only.
    if (item.state == WashState.missing && item.neighbour) return false;
    // Fixing a wrong key replaces it with the public one; a private channel
    // of the same name would lose its key. The user ticks it on purpose.
    if (item.state == WashState.wrongKey) return false;
    return true;
  }

  bool _isOn(WashItem item, List<Region> known) =>
      _choice[_keyOf(item)] ?? _defaultOn(item, known);

  void _setPlace(ScopePlace? place, double? km) {
    setState(() {
      _place = place;
      _placeKm = km;
      _choice.clear();
    });
  }

  void _usePoint(double lat, double lon, {bool quiet = false}) {
    final rules = _rules;
    if (rules == null) return;
    final hit = rules.nearest(lat, lon);
    if (hit == null || hit.km > _maxPlaceKm) {
      if (!quiet) {
        showDismissibleSnackBar(
          context,
          content: Text(context.l10n.channelCheck_tooFar),
        );
      }
      return;
    }
    _setPlace(hit.place, hit.km);
  }

  void _useNodePosition({bool quiet = false}) {
    final connector = context.read<MeshCoreConnector>();
    final lat = connector.selfLatitude;
    final lon = connector.selfLongitude;
    if (lat == null || lon == null || (lat == 0 && lon == 0)) {
      if (!quiet) {
        showDismissibleSnackBar(
          context,
          content: Text(context.l10n.channelCheck_noNodePosition),
        );
      }
      return;
    }
    _usePoint(lat, lon, quiet: quiet);
  }

  Future<void> _enterPostcode() async {
    final rules = _rules;
    if (rules == null) return;
    final controller = TextEditingController(text: _place?.post ?? '');
    final post = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        final l10n = dialogContext.l10n;
        return AlertDialog(
          title: Text(l10n.channelCheck_postcode),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            maxLength: 4,
            decoration: InputDecoration(
              hintText: l10n.channelCheck_postcodeHint,
            ),
            onSubmitted: (value) => Navigator.pop(dialogContext, value.trim()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.common_cancel),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, controller.text.trim()),
              child: Text(l10n.common_ok),
            ),
          ],
        );
      },
    );
    controller.dispose();
    if (post == null || post.isEmpty || !mounted) return;
    final place = rules.placeByPost(post);
    if (place == null) {
      showDismissibleSnackBar(
        context,
        content: Text(context.l10n.channelCheck_postcodeUnknown(post)),
      );
      return;
    }
    _setPlace(place, null);
  }

  Future<void> _pickOnMap() async {
    final place = _place;
    final picked = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute<LatLng>(
        builder: (context) => LocationPickerScreen(
          initial: place == null ? null : LatLng(place.lat, place.lon),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    _usePoint(picked.latitude, picked.longitude);
  }

  Future<void> _fix(MeshCoreConnector connector, List<WashItem> items) async {
    final l10n = context.l10n;
    if (!connector.isConnected) {
      showDismissibleSnackBar(
        context,
        content: Text(l10n.settings_requiresConnection),
      );
      return;
    }
    if (connector.isSyncingChannels || !connector.hasLoadedChannels) {
      showDismissibleSnackBar(
        context,
        content: Text(l10n.channels_waitForSync),
      );
      return;
    }
    final newKeys = items
        .where((i) => i.state == WashState.wrongKey)
        .map((i) => i.channel.hashtag)
        .toList();
    if (newKeys.isNotEmpty) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.channelCheck_replaceKeysTitle(newKeys.length)),
          content: Text(l10n.channelCheck_replaceKeysBody(newKeys.join(', '))),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.common_cancel),
            ),
            FilledButton(
              key: const ValueKey('channel_check_replace_keys'),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.channelCheck_replaceKeys),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    setState(() => _busy = true);
    var fixed = 0;
    try {
      final used = {
        ...connector.channels.map((c) => c.index),
        ...connector.unconfirmedChannelSlots,
      };
      final slots = <MapEntry<WashItem, int>>[];
      var wroteChannels = false;
      for (final item in items) {
        final rule = item.channel;
        switch (item.state) {
          case WashState.ok:
            continue;
          case WashState.wrongRegion:
            slots.add(MapEntry(item, item.slot!));
          case WashState.missing:
          case WashState.wrongKey:
            var slot = item.slot;
            if (slot == null) {
              for (var i = 0; i < connector.maxChannels; i++) {
                if (!used.contains(i)) {
                  slot = i;
                  break;
                }
              }
              if (slot == null) throw StateError(l10n.channels_noFreeSlots);
              used.add(slot);
            }
            await connector.sendFrame(
              buildSetChannelFrame(
                slot,
                rule.hashtag,
                Channel.derivePskFromHashtag(rule.name),
              ),
              waitForGenericAck: true,
            );
            wroteChannels = true;
            slots.add(MapEntry(item, slot));
        }
      }
      if (wroteChannels) await connector.getChannels(force: true);
      final regionStore = RegionStore();
      final known = regionStore.loadRegions();
      for (final entry in slots) {
        final scope = entry.key.channel.scope;
        await connector.setChannelRegion(entry.value, scope);
        if (!known.contains(scope)) {
          regionStore.addRegion(scope);
          known.add(scope);
        }
        fixed++;
      }
      if (mounted) {
        showDismissibleSnackBar(
          context,
          content: Text(l10n.channelCheck_fixed(fixed)),
        );
      }
    } catch (e) {
      appLogger.warn('Fixing channels: $e', tag: 'ChannelCheck');
      if (mounted) {
        showDismissibleSnackBar(
          context,
          content: Text(l10n.channelCheck_fixFailed),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _choice.clear();
          _known = RegionStore().loadRegions();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final connector = context.watch<MeshCoreConnector>();
    final rules = _rules;
    final place = _place;
    final known = _known;

    WashPlan? plan;
    if (rules != null && place != null && connector.hasLoadedChannels) {
      plan = planWash(
        rules,
        place,
        connector.channels,
        connector.getChannelRegion,
      );
    }
    final selected = [
      for (final item in plan?.items ?? const <WashItem>[])
        if (item.state != WashState.ok && _isOn(item, known)) item,
    ];

    final children = <Widget>[];
    if (_loadError != null) {
      children.add(
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(l10n.channelCheck_loadFailed),
        ),
      );
    } else if (rules == null) {
      children.add(
        const Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    } else {
      children.addAll(_placeSection(context, rules, place));
      if (place != null && !connector.isConnected) {
        children.add(
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(l10n.settings_requiresConnection),
          ),
        );
      } else if (place != null && plan == null) {
        children.add(
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(l10n.channels_waitForSync),
          ),
        );
      } else if (plan != null) {
        final expected = plan.items.where((i) => i.expected).toList();
        final extra = plan.items.where((i) => !i.expected).toList();
        children.add(
          SectionHeader(
            l10n.channelCheck_channelsForPlace,
            trailing: TextButton(
              onPressed: _busy
                  ? null
                  : () => pushRegionManagementScreen(context).then((_) {
                      if (mounted) {
                        setState(() => _known = RegionStore().loadRegions());
                      }
                    }),
              child: Text(l10n.channelCheck_fetchRegions),
            ),
          ),
        );
        children.addAll(expected.map((i) => _itemTile(context, i, known)));
        if (extra.isNotEmpty || plan.others.isNotEmpty) {
          children.add(SectionHeader(l10n.channelCheck_otherChannels));
          children.addAll(extra.map((i) => _itemTile(context, i, known)));
          for (final c in plan.others) {
            children.add(
              ListTile(
                leading: const Icon(Icons.remove_circle_outline),
                title: Text(c.name.isEmpty ? '#${c.index}' : c.name),
                subtitle: Text(l10n.channelCheck_unchanged),
              ),
            );
          }
        }
        children.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              l10n.channelCheck_rulesInfo(rules.standard, rules.built),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.channelCheck_title), centerTitle: true),
      body: ListView(children: children),
      bottomNavigationBar: plan == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton.icon(
                  onPressed: _busy || selected.isEmpty
                      ? null
                      : () => _fix(connector, selected),
                  icon: _busy
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.cleaning_services_outlined),
                  label: Text(
                    _busy
                        ? l10n.channelCheck_fixing
                        : selected.isEmpty
                        ? l10n.channelCheck_allGood
                        : l10n.channelCheck_fixSelected(selected.length),
                  ),
                ),
              ),
            ),
    );
  }

  List<Widget> _placeSection(
    BuildContext context,
    ScopeRules rules,
    ScopePlace? place,
  ) {
    final l10n = context.l10n;
    final km = _placeKm;
    return [
      SectionHeader(l10n.channelCheck_place),
      ListTile(
        leading: const Icon(Icons.place_outlined),
        title: Text(
          place == null
              ? l10n.channelCheck_noPlace
              : l10n.channelCheck_placeLabel(
                  place.post,
                  _titleCase(place.name),
                ),
        ),
        subtitle: place == null || km == null
            ? null
            : Text(l10n.channelCheck_nearest(km.toStringAsFixed(1))),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _useNodePosition(),
              icon: const Icon(Icons.my_location),
              label: Text(l10n.channelCheck_useNodePosition),
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : _enterPostcode,
              icon: const Icon(Icons.dialpad),
              label: Text(l10n.channelCheck_postcode),
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : _pickOnMap,
              icon: const Icon(Icons.map_outlined),
              label: Text(l10n.channelCheck_pickOnMap),
            ),
          ],
        ),
      ),
    ];
  }

  Widget _itemTile(BuildContext context, WashItem item, List<Region> known) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final rule = item.channel;
    final (
      String stateLabel,
      Color stateColor,
      IconData stateIcon,
    ) = switch (item.state) {
      WashState.ok => (
        l10n.channelCheck_stateOk,
        scheme.primary,
        Icons.check_circle_outline,
      ),
      WashState.missing => (
        l10n.channelCheck_stateMissing,
        scheme.tertiary,
        Icons.add_circle_outline,
      ),
      WashState.wrongRegion => (
        l10n.channelCheck_stateWrongRegion,
        scheme.tertiary,
        Icons.landscape_outlined,
      ),
      WashState.wrongKey => (
        l10n.channelCheck_stateWrongKey,
        scheme.error,
        Icons.key_outlined,
      ),
    };
    final lines = <String>[
      l10n.channelCheck_region(rule.scope),
      if (item.state == WashState.wrongRegion ||
          item.state == WashState.wrongKey)
        l10n.channelCheck_regionNow(
          item.currentRegion.isEmpty
              ? l10n.channelCheck_regionNone
              : item.currentRegion,
        ),
      if (item.neighbour) l10n.channelCheck_neighbour,
      if (item.state != WashState.ok && !known.contains(rule.scope))
        l10n.channelCheck_regionNotFetched,
    ];
    final title = Row(
      children: [
        Expanded(child: Text(rule.hashtag)),
        const SizedBox(width: 8),
        StatusChip(label: stateLabel, color: stateColor, icon: stateIcon),
      ],
    );
    final subtitle = Text(lines.join('\n'));
    if (item.state == WashState.ok) {
      return ListTile(
        leading: Icon(Icons.check, color: scheme.primary),
        title: title,
        subtitle: subtitle,
      );
    }
    return CheckboxListTile(
      value: _isOn(item, known),
      onChanged: _busy
          ? null
          : (value) => setState(() => _choice[_keyOf(item)] = value ?? false),
      controlAffinity: ListTileControlAffinity.leading,
      title: title,
      subtitle: subtitle,
    );
  }

  static String _titleCase(String s) => s
      .toLowerCase()
      .split(' ')
      .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
      .join(' ');
}
