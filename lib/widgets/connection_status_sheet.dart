import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart';
import '../l10n/l10n.dart';
import '../models/contact.dart';
import '../theme/mesh_theme.dart';
import 'battery_indicator.dart';
import 'mesh_ui.dart';
import 'radio_stats_entry.dart';
import 'snr_indicator.dart';

/// One place that explains the app bar indicators: how the app is connected
/// to the radio, its battery, the repeaters it hears directly (what the
/// signal bars show) and a way into the radio statistics.
Future<void> showConnectionStatusSheet(
  BuildContext context,
  MeshCoreConnector connector,
) {
  return showMeshSheet<void>(
    context,
    builder: (_) => ListenableBuilder(
      listenable: connector,
      builder: (_, _) =>
          _ConnectionStatusBody(connector: connector, outerContext: context),
    ),
  );
}

class _ConnectionStatusBody extends StatelessWidget {
  final MeshCoreConnector connector;

  /// The context the sheet was opened from, still valid after it closes.
  final BuildContext outerContext;

  const _ConnectionStatusBody({
    required this.connector,
    required this.outerContext,
  });

  String _ago(BuildContext context, DateTime at) {
    final l10n = context.l10n;
    final diff = DateTime.now().difference(at);
    if (diff.inMinutes < 1) {
      return l10n.connStatus_secondsAgo('${diff.inSeconds.clamp(0, 59)}');
    }
    return l10n.connStatus_minutesAgo('${diff.inMinutes}');
  }

  String _repeaterName(DirectRepeater r) {
    for (final c in connector.contacts) {
      if (c.type != advTypeRepeater && c.type != advTypeRoom) continue;
      if (r.contactKeyHex != null && c.publicKeyHex == r.contactKeyHex) {
        return c.name;
      }
    }
    final prefix = r.pubkeyPrefix;
    Contact? match;
    for (final c in connector.contacts) {
      if (c.type != advTypeRepeater && c.type != advTypeRoom) continue;
      if (c.publicKey.length < prefix.length) continue;
      if (listEquals(c.publicKey.sublist(0, prefix.length), prefix)) {
        if (match != null) return r.pubkeyPrefixHex;
        match = c;
      }
    }
    return match?.name ?? r.pubkeyPrefixHex;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    final String link;
    final IconData linkIcon;
    switch (connector.activeTransport) {
      case MeshCoreTransportType.bluetooth:
        link = l10n.connStatus_bluetooth;
        linkIcon = Icons.bluetooth;
      case MeshCoreTransportType.usb:
        link = l10n.connStatus_usb;
        linkIcon = Icons.usb;
      case MeshCoreTransportType.tcp:
        final endpoint = connector.activeTcpEndpoint;
        link = endpoint == null || endpoint.isEmpty
            ? l10n.connStatus_tcp
            : l10n.connStatus_tcpTo(endpoint);
        linkIcon = Icons.wifi;
      case MeshCoreTransportType.review:
        link = l10n.connStatus_review;
        linkIcon = Icons.visibility_outlined;
    }

    final percent = connector.batteryPercent;
    final millivolts = connector.batteryMillivolts;
    final battery = batteryUiForPercent(percent);
    final batteryText = percent == null
        ? '—'
        : millivolts == null
        ? '$percent%'
        : '$percent% (${(millivolts / 1000).toStringAsFixed(2)} V)';

    final repeaters = [...connector.directRepeaters]
      ..removeWhere((r) => r.isStale())
      ..sort((a, b) => b.snr.compareTo(a.snr));

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            BottomSheetHeader(title: connector.deviceDisplayName),
            ListTile(
              leading: Icon(linkIcon),
              title: Text(l10n.connStatus_link),
              subtitle: Text(link),
            ),
            ListTile(
              leading: Icon(battery.icon, color: battery.color),
              title: Text(l10n.connStatus_battery),
              subtitle: Text(batteryText),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.cell_tower),
              title: Text(l10n.connStatus_repeatersTitle),
              subtitle: Text(l10n.connStatus_repeatersHelp),
            ),
            if (repeaters.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(72, 0, 16, 12),
                child: Text(l10n.connStatus_noRepeaters, style: muted),
              ),
            for (final r in repeaters.take(5))
              ListTile(
                dense: true,
                contentPadding: const EdgeInsets.fromLTRB(72, 0, 16, 0),
                title: Text(
                  _repeaterName(r),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(_ago(context, r.lastUpdated), style: muted),
                trailing: Builder(
                  builder: (context) {
                    final ui = snrUiFromSNR(r.snr, connector.currentSf);
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(ui.icon, size: 18, color: ui.color),
                        const SizedBox(width: 6),
                        Text(
                          ui.text,
                          style: MeshTheme.mono(fontSize: 13, color: ui.color),
                        ),
                      ],
                    );
                  },
                ),
              ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.graphic_eq),
              title: Text(l10n.connStatus_activityTitle),
              subtitle: Text(l10n.connStatus_activityHelp),
              trailing: const Icon(Icons.chevron_right),
              onTap: connector.supportsCompanionRadioStats
                  ? () {
                      Navigator.pop(context);
                      if (outerContext.mounted) {
                        pushCompanionRadioStatsScreen(outerContext);
                      }
                    }
                  : null,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Text(l10n.connStatus_wifiNote, style: muted),
            ),
          ],
        ),
      ),
    );
  }
}
