import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../connector/meshcore_connector.dart';
import '../../helpers/snack_bar_builder.dart';
import '../../l10n/l10n.dart';
import '../../services/simple_mode_service.dart';
import '../../theme/mesh_theme.dart';
import '../../utils/platform_info.dart';
import '../../widgets/simple_mode_ui.dart';
import 'simple_inbox_screen.dart';
import 'simple_pick_recipient_screen.dart';
import 'simple_settings_screen.dart';

/// Simple Mode start screen: whether the radio is connected, and two big
/// buttons, Messages and Write.
///
/// Connects to the last radio by itself. While no radio is connected and no
/// reconnect is under way it shows one message and one button instead.
class SimpleHomeScreen extends StatefulWidget {
  const SimpleHomeScreen({super.key});

  @override
  State<SimpleHomeScreen> createState() => _SimpleHomeScreenState();
}

class _SimpleHomeScreenState extends State<SimpleHomeScreen> {
  bool _reconnecting = false;

  @override
  void initState() {
    super.initState();
    final connector = context.read<MeshCoreConnector>();
    if (connector.state == MeshCoreConnectionState.disconnected &&
        !connector.isAutoReconnectScheduled &&
        _canReconnect(connector)) {
      // Shown as "Connecting" from the first frame, not as offline.
      _reconnecting = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_connect(showFailure: false));
      });
    }
  }

  static bool _canReconnect(MeshCoreConnector connector) {
    final radio = connector.lastRadio;
    return !PlatformInfo.isWeb &&
        radio != null &&
        (radio.canReconnectBle || radio.canReconnectTcp);
  }

  Future<void> _reconnect() async {
    if (_reconnecting) return;
    setState(() => _reconnecting = true);
    await _connect(showFailure: true);
  }

  Future<void> _connect({required bool showFailure}) async {
    final connector = context.read<MeshCoreConnector>();
    final failedText = context.l10n.simpleMode_reconnectFailed;
    final connected = await connector.reconnectToLastRadio();
    if (!mounted) return;
    setState(() => _reconnecting = false);
    if (!connected && showFailure) {
      showDismissibleSnackBar(context, content: Text(failedText));
    }
  }

  void _push(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final connector = context.watch<MeshCoreConnector>();
    final service = context.watch<SimpleModeService>();
    final waiting =
        _reconnecting ||
        connector.isAutoReconnectScheduled ||
        connector.state == MeshCoreConnectionState.connecting;
    if (!connector.isConnected && !waiting) {
      return _DisconnectedView(
        canReconnect: _canReconnect(connector),
        onReconnect: _reconnect,
        onSettings: () => _push(const SimpleSettingsScreen()),
      );
    }

    final l10n = context.l10n;
    final unread = service.unreadCount(connector);
    final name = connector.selfName;
    return SimpleModePage(
      showBack: false,
      children: [
        const SimpleConnectionBanner(),
        if (name != null && name.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 20, 4, 0),
            child: Semantics(
              header: true,
              child: Text(
                l10n.simpleMode_hello(name),
                style: SimpleText.heading(context),
              ),
            ),
          ),
        const SizedBox(height: 20),
        SimpleBigButton(
          icon: Icons.chat_bubble_outline,
          label: l10n.simpleMode_messages,
          badge: unread > 0 ? l10n.simpleMode_newCount(unread) : null,
          onTap: () => _push(const SimpleInboxScreen()),
        ),
        const SizedBox(height: 16),
        SimpleBigButton(
          icon: Icons.edit_outlined,
          label: l10n.simpleMode_write,
          filled: true,
          onTap: () => _push(const SimplePickRecipientScreen()),
        ),
        const SizedBox(height: 16),
        Center(
          child: TextButton.icon(
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 56),
              textStyle: SimpleText.meta(context),
            ),
            icon: const Icon(Icons.settings_outlined, size: 24),
            label: Text(l10n.common_settings),
            onPressed: () => _push(const SimpleSettingsScreen()),
          ),
        ),
      ],
    );
  }
}

class _DisconnectedView extends StatelessWidget {
  final bool canReconnect;
  final VoidCallback onReconnect;
  final VoidCallback onSettings;

  const _DisconnectedView({
    required this.canReconnect,
    required this.onReconnect,
    required this.onSettings,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return SimpleModePage(
      showBack: false,
      children: [
        const SizedBox(height: 24),
        Semantics(
          liveRegion: true,
          child: Container(
            decoration: BoxDecoration(
              color: scheme.errorContainer,
              borderRadius: BorderRadius.circular(MeshRadii.xl),
              border: Border.all(color: scheme.error, width: 2),
            ),
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
            child: Column(
              children: [
                Icon(
                  Icons.portable_wifi_off,
                  size: 72,
                  color: scheme.onErrorContainer,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.simpleMode_disconnectedTitle,
                  textAlign: TextAlign.center,
                  style: SimpleText.heading(
                    context,
                  ).copyWith(color: scheme.onErrorContainer),
                ),
                const SizedBox(height: 12),
                Text(
                  canReconnect
                      ? l10n.simpleMode_disconnectedText
                      : l10n.simpleMode_noRadioText,
                  textAlign: TextAlign.center,
                  style: SimpleText.body(
                    context,
                  ).copyWith(color: scheme.onErrorContainer),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        if (canReconnect) ...[
          SimplePrimaryButton(
            label: l10n.simpleMode_reconnect,
            icon: Icons.refresh,
            onPressed: onReconnect,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.simpleMode_autoReconnectNote,
            textAlign: TextAlign.center,
            style: SimpleText.meta(context),
          ),
        ],
        const SizedBox(height: 24),
        Center(
          child: TextButton.icon(
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 56),
              textStyle: SimpleText.meta(context),
            ),
            icon: const Icon(Icons.settings_outlined, size: 24),
            label: Text(l10n.common_settings),
            onPressed: onSettings,
          ),
        ),
      ],
    );
  }
}
