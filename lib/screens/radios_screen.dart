import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n.dart';
import '../services/remote_radio/radio_switch.dart';
import '../services/remote_radio/remote_links.dart';
import '../services/remote_radio/remote_radio_models.dart';
import '../services/remote_radio/remote_radio_store.dart';
import '../storage/known_radios_store.dart';
import '../storage/last_radio_store.dart';
import '../theme/mesh_theme.dart';
import '../utils/main_navigation.dart';
import '../widgets/adaptive_app_bar_title.dart';
import '../widgets/empty_state.dart';
import '../widgets/mesh_ui.dart';
import 'add_radio_screen.dart';

/// What went wrong with a radio at home, in few words.
String remoteRadioProblem(
  AppLocalizations l10n,
  RemoteRadioError error,
  String pcName,
) => switch (error) {
  RemoteRadioError.unreachable ||
  RemoteRadioError.unknownPc => l10n.radios_computerNoAnswer(pcName),
  RemoteRadioError.notApproved => l10n.remoteRadio_errorNotApproved,
  RemoteRadioError.blocked => l10n.remoteRadio_errorBlocked,
  RemoteRadioError.busy => l10n.remoteRadio_errorBusy,
  RemoteRadioError.gone => l10n.radios_gone,
  RemoteRadioError.pin => l10n.radios_pinWrong,
  RemoteRadioError.exists => l10n.radios_exists,
  RemoteRadioError.full => l10n.radios_full,
  RemoteRadioError.bad => l10n.radios_oldProgram(pcName),
  RemoteRadioError.radio => l10n.radios_noAnswer,
};

/// Opens the list, and comes back to the same page when a radio is chosen.
void openRadios(BuildContext context) {
  Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const RadiosScreen()));
}

/// LA8DKA fork: every radio this phone can use, at home and nearby. One tap
/// changes radio.
class RadiosScreen extends StatefulWidget {
  const RadiosScreen({super.key, this.home = false});

  /// The first page of the app, before any radio has been used.
  final bool home;

  @override
  State<RadiosScreen> createState() => _RadiosScreenState();
}

class _RadiosScreenState extends State<RadiosScreen> {
  final RemoteRadioStore _store = RemoteRadioStore();
  final KnownRadiosStore _known = KnownRadiosStore();
  late List<RemotePc> _pcs = _store.loadPcs();
  late List<LastRadio> _nearby = _known.load();

  /// The row being connected, and what went wrong with each row, by key.
  String? _connecting;
  final Map<String, String> _problems = {};

  /// PCs that did not answer when this page asked for their radios.
  final Map<String, RemoteRadioError> _silent = {};

  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
  }

  void _reload() {
    if (!mounted) return;
    setState(() {
      _pcs = _store.loadPcs();
      _nearby = _known.load();
    });
  }

  Future<void> _refresh() => Future.wait([
    for (final pc in _store.loadPcs())
      () async {
        try {
          await RemoteLinks.instance.refresh(pc);
          _silent.remove(pc.id);
        } on RemoteRadioException catch (e) {
          _silent[pc.id] = e.error;
        }
        _reload();
      }(),
  ]);

  static String _pcKey(RemotePc pc, RemoteRadio? radio) =>
      remoteHostFor(pc.id, radio?.id);

  static String _nearbyKey(LastRadio radio) =>
      '${radio.transport}:${radio.publicKeyHex}';

  Future<void> _use(
    String key,
    String pcName,
    Future<void> Function(MeshCoreConnector connector) change,
  ) async {
    final connector = context.read<MeshCoreConnector>();
    final before = connector.lastRadio?.publicKeyHex;
    final l10n = context.l10n;
    setState(() {
      _connecting = key;
      _problems.clear();
    });
    String? problem;
    try {
      await change(connector);
    } on RemoteRadioException catch (e) {
      problem = remoteRadioProblem(l10n, e.error, pcName);
    }
    if (!mounted) return;
    if (problem == null) return _done(before);
    setState(() {
      _connecting = null;
      _problems[key] = problem!;
    });
  }

  /// Back to where the person was. The pages about another radio's contacts
  /// have nothing to show any more, so then to the main page they were on.
  void _done(String? before) {
    final now = context.read<MeshCoreConnector>().lastRadio?.publicKeyHex;
    if (widget.home || before == null) {
      return navigateToMainAfterConnect(context);
    }
    final navigator = Navigator.of(context);
    now == before
        ? navigator.pop()
        : navigator.popUntil((route) => route.isFirst);
  }

  void _tapRemote(RemotePc pc, RemoteRadio? radio) {
    final connector = context.read<MeshCoreConnector>();
    if (isConnectedToHost(connector, _pcKey(pc, radio))) {
      return _done(connector.lastRadio?.publicKeyHex);
    }
    unawaited(
      _use(_pcKey(pc, radio), pc.name, (c) => switchToRemote(c, pc, radio)),
    );
  }

  void _tapNearby(LastRadio radio) {
    final connector = context.read<MeshCoreConnector>();
    if (isConnectedTo(connector, radio)) return _done(radio.publicKeyHex);
    unawaited(_use(_nearbyKey(radio), '', (c) => switchToKnown(c, radio)));
  }

  Future<void> _add() async {
    final added = await Navigator.of(context).push<AddedRadio>(
      MaterialPageRoute(builder: (_) => const AddRadioScreen()),
    );
    if (!mounted) return;
    _reload();
    if (added != null) {
      final pc = _store.pc(added.pcId);
      final radio = pc?.radios?.where((r) => r.id == added.radioId).firstOrNull;
      if (pc != null && (radio != null || pc.radios == null)) {
        _tapRemote(pc, radio);
      }
    }
  }

  // ------------------------------------------------------- name and removal

  Future<void> _manageRemote(RemotePc pc, RemoteRadio? radio) async {
    final l10n = context.l10n;
    final choice = await showMeshSheet<String>(
      context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BottomSheetHeader(title: radio?.name ?? pc.name),
          if (radio != null) ...[
            _SheetRow(Icons.edit_outlined, l10n.shareRadio_rename, 'rename'),
            _SheetRow(
              Icons.delete_outline,
              l10n.radios_removeFrom(pc.name),
              'remove',
            ),
          ],
          _SheetRow(Icons.link_off, l10n.radios_forget(pc.name), 'forget'),
          const SizedBox(height: 12),
        ],
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case 'rename':
        final name = await askText(
          context,
          title: l10n.shareRadio_rename,
          initial: radio!.name,
          check: (text) => text.isEmpty ? '' : null,
          length: 40,
        );
        if (name != null) {
          await _change(
            pc,
            () => RemoteLinks.instance.rename(pc, radio.id, name),
          );
        }
      case 'remove':
        if (await _sure(
          l10n.radios_removeFrom(pc.name),
          l10n.radios_removeBody(pc.name),
        )) {
          await _letGo(remoteHostFor(pc.id, radio!.id));
          await _change(pc, () => RemoteLinks.instance.remove(pc, radio.id));
        }
      case 'forget':
        if (await _sure(
          l10n.radios_forget(pc.name),
          l10n.remoteRadio_removeBody,
        )) {
          for (final r in <RemoteRadio?>[null, ...?pc.radios]) {
            await _letGo(_pcKey(pc, r));
          }
          await _store.removePc(pc.id);
          await RemoteLinks.instance.forget(pc.id);
          _silent.remove(pc.id);
          _reload();
        }
    }
  }

  /// A radio that is removed must not be reconnected to for ever.
  Future<void> _letGo(String host) async {
    final connector = context.read<MeshCoreConnector>();
    if (!isSameRemoteHost(connector.lastRadio?.tcpHost, host)) return;
    connector.isConnected
        ? await connector.disconnect(manual: true)
        : connector.cancelAutoReconnect();
  }

  Future<void> _change(RemotePc pc, Future<void> Function() change) async {
    try {
      await change();
      _silent.remove(pc.id);
    } on RemoteRadioException catch (e) {
      _silent[pc.id] = e.error;
    }
    _reload();
  }

  Future<void> _manageNearby(LastRadio radio) async {
    final l10n = context.l10n;
    final choice = await showMeshSheet<String>(
      context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BottomSheetHeader(title: _nameOf(radio)),
          _SheetRow(Icons.delete_outline, l10n.common_remove, 'remove'),
          const SizedBox(height: 12),
        ],
      ),
    );
    if (choice != 'remove') return;
    await _known.remove(radio);
    _reload();
  }

  Future<bool> _sure(String title, String body) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(context.l10n.common_cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(context.l10n.common_remove),
            ),
          ],
        ),
      ) ??
      false;

  void _help() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(context.l10n.radios_title),
      content: SingleChildScrollView(child: Text(context.l10n.radios_help)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.common_close),
        ),
      ],
    ),
  );

  static String _nameOf(LastRadio radio) => radio.name.isNotEmpty
      ? radio.name
      : radio.bleDisplayName ?? radio.tcpHost ?? '';

  // ----------------------------------------------------------------- drawing

  List<Widget> _pcRows(RemotePc pc, MeshCoreConnector connector) {
    final l10n = context.l10n;
    final silent = _silent[pc.id];
    final radios = pc.radios;
    return [
      if (_pcs.length > 1) SectionHeader(pc.name),
      if (silent != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
          child: Text(
            remoteRadioProblem(l10n, silent, pc.name),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      for (final radio in radios ?? <RemoteRadio?>[null])
        _row(
          key: _pcKey(pc, radio),
          icon: Icons.home_outlined,
          name: radio?.name ?? pc.name,
          connected: isConnectedToHost(connector, _pcKey(pc, radio)),
          waiting: _isWaiting(
            connector,
            isSameRemoteHost(connector.lastRadio?.tcpHost, _pcKey(pc, radio)),
          ),
          onTap: () => _tapRemote(pc, radio),
          onManage: () => _manageRemote(pc, radio),
        ),
      if (radios != null && radios.isEmpty)
        ListTile(
          minTileHeight: 60,
          leading: const Icon(Icons.computer),
          title: Text(l10n.radios_computerEmpty(pc.name)),
          onTap: _add,
          onLongPress: () => _manageRemote(pc, null),
          trailing: IconButton(
            icon: const Icon(Icons.more_vert),
            tooltip: l10n.radios_manage(pc.name),
            onPressed: () => _manageRemote(pc, null),
          ),
        ),
    ];
  }

  /// The app is trying to get back to this radio on its own.
  bool _isWaiting(MeshCoreConnector connector, bool last) =>
      last &&
      _connecting == null &&
      (connector.isAutoReconnectScheduled ||
          connector.state == MeshCoreConnectionState.connecting);

  Widget _row({
    required String key,
    required IconData icon,
    required String name,
    required bool connected,
    required bool waiting,
    required VoidCallback onTap,
    required VoidCallback onManage,
  }) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final connecting = _connecting == key;
    final silent = connected && context.read<MeshCoreConnector>().isRadioSilent;
    final problem = silent ? l10n.radios_noAnswer : _problems[key];
    return ListTile(
      key: ValueKey('radio_$key'),
      minTileHeight: 60,
      leading: Icon(icon, color: connected ? MeshPalette.signal : null),
      title: Text(
        name,
        style: connected ? const TextStyle(fontWeight: FontWeight.w700) : null,
      ),
      subtitle: connecting
          ? Text(l10n.scanner_connecting)
          : waiting
          ? Text(
              l10n.appBar_reconnecting,
              style: const TextStyle(color: MeshPalette.warn),
            )
          : problem != null
          ? Text(problem, style: TextStyle(color: scheme.error))
          : connected
          ? Text(
              l10n.radios_connected,
              style: const TextStyle(color: MeshPalette.signal),
            )
          : null,
      trailing: connecting
          ? const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            )
          : waiting
          ? IconButton(
              icon: const Icon(Icons.close),
              tooltip: l10n.connectSheet_stopReconnecting,
              onPressed: () {
                final connector = context.read<MeshCoreConnector>();
                connector.isAutoReconnectScheduled
                    ? connector.cancelAutoReconnect()
                    : unawaited(connector.disconnect(manual: true));
              },
            )
          : IconButton(
              icon: const Icon(Icons.more_vert),
              tooltip: l10n.radios_manage(name),
              onPressed: _connecting == null ? onManage : null,
            ),
      // One change at a time.
      onTap: _connecting == null ? onTap : null,
      onLongPress: _connecting == null ? onManage : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final connector = context.watch<MeshCoreConnector>();
    final empty = _pcs.isEmpty && _nearby.isEmpty;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        // Leaving in the middle of a change stops it.
        if (didPop &&
            _connecting != null &&
            connector.state == MeshCoreConnectionState.connecting) {
          unawaited(connector.disconnect(manual: true));
        }
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: !widget.home,
          title: AdaptiveAppBarTitle(l10n.radios_title),
          actions: [
            IconButton(
              icon: const Icon(Icons.help_outline),
              tooltip: l10n.radios_helpTooltip,
              onPressed: _help,
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: empty
                    ? EmptyState(
                        icon: Icons.cell_tower,
                        title: l10n.radios_none,
                      )
                    : RefreshIndicator(
                        onRefresh: _refresh,
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          children: [
                            for (final pc in _pcs) ..._pcRows(pc, connector),
                            for (final radio in _nearby)
                              _row(
                                key: _nearbyKey(radio),
                                icon: radio.canReconnectBle
                                    ? Icons.bluetooth
                                    : Icons.lan_outlined,
                                name: _nameOf(radio),
                                connected: isConnectedTo(connector, radio),
                                waiting: _isWaiting(
                                  connector,
                                  connector.lastRadio != null &&
                                      KnownRadiosStore.isSame(
                                        connector.lastRadio!,
                                        radio,
                                      ),
                                ),
                                onTap: () => _tapNearby(radio),
                                onManage: () => _manageNearby(radio),
                              ),
                          ],
                        ),
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: OutlinedButton.icon(
                  key: const ValueKey('radios_add'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 52),
                  ),
                  onPressed: _connecting == null ? _add : null,
                  icon: const Icon(Icons.add),
                  label: Text(l10n.radios_add),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetRow extends StatelessWidget {
  const _SheetRow(this.icon, this.text, this.value);

  final IconData icon;
  final String text;
  final String value;

  @override
  Widget build(BuildContext context) => ListTile(
    minTileHeight: 56,
    leading: Icon(icon),
    title: Text(text),
    onTap: () => Navigator.of(context).pop(value),
  );
}

/// The radio's name at the top of the main pages, and how it is doing. The
/// whole title is one button that opens [RadiosScreen].
class RadioTitle extends StatelessWidget {
  const RadioTitle(this.title, {super.key, this.compact = false});

  final String title;

  /// No room for the name; the icon alone tells.
  final bool compact;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: RemoteLinks.instance.problem,
    builder: (context, problem, _) {
      final l10n = context.l10n;
      final connector = context.watch<MeshCoreConnector>();
      final host = connector.lastRadio?.tcpHost;
      final pc = RemoteRadioStore().pc(remotePcIdOf(host) ?? '');
      final name = shownRadioName(connector);
      final connected = connector.isConnected;
      final silent = connector.isRadioSilent;
      final trying =
          connector.state == MeshCoreConnectionState.connecting ||
          connector.isAutoReconnectScheduled;
      final text = name == null || name.isEmpty
          ? l10n.connectSheet_chooseRadio
          : silent
          ? l10n.radios_noAnswer
          : connected
          ? name
          : trying && pc != null && problem != null
          ? remoteRadioProblem(l10n, problem, pc.name)
          : trying
          ? l10n.appBar_reconnecting
          : l10n.appBar_offlineSubtitle(name);
      final color = connected && !silent
          ? MeshPalette.signal
          : silent || trying
          ? MeshPalette.warn
          : Theme.of(context).colorScheme.onSurfaceVariant;
      return Semantics(
        button: true,
        child: InkWell(
          key: const ValueKey('app_bar_radio'),
          borderRadius: BorderRadius.circular(MeshRadii.sm),
          onTap: () => openRadios(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      pc != null
                          ? Icons.home_outlined
                          : connected || name != null
                          ? Icons.cell_tower
                          : Icons.add,
                      size: 16,
                      color: color,
                    ),
                    if (!compact) ...[
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          text,
                          style: TextStyle(fontSize: 14, color: color),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                    Icon(Icons.expand_more, size: 18, color: color),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
