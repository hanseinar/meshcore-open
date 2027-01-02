import 'package:flutter/material.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/widgets/battery_indicator.dart';
import 'package:provider/provider.dart';

import '../theme/mesh_theme.dart';
import '../l10n/l10n.dart';
import '../screens/radios_screen.dart';
import '../services/remote_radio/start_choice.dart';
import 'connect_sheet.dart';
import 'radio_stats_entry.dart';
import 'connection_status_sheet.dart';
import 'snr_indicator.dart';

class AppBarTitle extends StatelessWidget {
  final String title;
  final Widget? leading;
  final Widget? trailing;
  final bool indicators;
  final bool showBatteryIndicator;
  final bool subtitle;
  const AppBarTitle(
    this.title, {
    this.leading,
    this.trailing,
    this.indicators = true,
    this.showBatteryIndicator = true,
    this.subtitle = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final connector = context.watch<MeshCoreConnector>();
    final selfName = connector.selfName;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final compact = availableWidth < 170;
        final connected = connector.isConnected;
        final offlineName = connector.lastRadioName;
        final subtitleText = !subtitle || compact
            ? null
            : connector.isRadioSilent
            ? context.l10n.radios_noAnswer
            : connected
            ? selfName
            : offlineName != null && offlineName.isNotEmpty
            ? context.l10n.appBar_offlineSubtitle(offlineName)
            : context.l10n.appBar_offline;
        final showBattery = showBatteryIndicator && availableWidth >= 60;
        final showSnr = availableWidth >= 110;
        final showIndicators =
            connected && (showBattery || showSnr) && indicators;
        // LA8DKA fork: on a phone the title itself opens the list of radios.
        final radioTitle = StartChoice.canUseRemote && indicators && subtitle;
        final showConnect = !connected && indicators && !radioTitle;

        return Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            leading ?? const SizedBox.shrink(),
            Expanded(
              child: radioTitle
                  ? RadioTitle(title, compact: availableWidth < 120)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (subtitleText != null)
                          Text(
                            subtitleText,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
            ),
            if (showIndicators) const SizedBox(width: 6),
            // One tap target for all indicators: it opens a sheet that
            // explains each of them.
            if (showIndicators)
              Semantics(
                button: true,
                label: context.l10n.connStatus_open,
                child: InkWell(
                  key: const ValueKey('app_bar_status'),
                  borderRadius: BorderRadius.circular(MeshRadii.sm),
                  onTap: () => showConnectionStatusSheet(context, connector),
                  child: IgnorePointer(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (showBattery) BatteryIndicator(connector: connector),
                        if (showSnr) SNRIndicator(connector: connector),
                        if (connector.supportsCompanionRadioStats)
                          const RadioStatsIconButton(compact: true),
                      ],
                    ),
                  ),
                ),
              ),
            if (showConnect) const SizedBox(width: 6),
            if (showConnect) ConnectButton(iconOnly: availableWidth < 220),
            trailing ?? const SizedBox.shrink(),
          ],
        );
      },
    );
  }
}
