import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../helpers/snack_bar_builder.dart';
import '../l10n/l10n.dart';
import '../services/remote_radio/remote_radio_models.dart';
import '../services/remote_radio/remote_radio_store.dart';
import '../utils/main_navigation.dart';
import '../widgets/adaptive_app_bar_title.dart';
import '../widgets/empty_state.dart';
import '../widgets/mesh_ui.dart';
import '../widgets/qr_scanner_widget.dart';
import 'connect_screen.dart';

/// LA8DKA fork: the PCs at home whose radio this phone may use.
class RemoteRadioScreen extends StatefulWidget {
  const RemoteRadioScreen({super.key, this.home = false});

  /// The first page of the app, with a way to connect a radio nearby.
  final bool home;

  @override
  State<RemoteRadioScreen> createState() => _RemoteRadioScreenState();
}

class _RemoteRadioScreenState extends State<RemoteRadioScreen> {
  final RemoteRadioStore _store = RemoteRadioStore();
  late List<RemotePc> _pcs = _store.loadPcs();
  String? _connectingId;

  Future<void> _scan() async {
    final text = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const _RemoteRadioScanScreen()),
    );
    if (text != null && mounted) await _use(text);
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (mounted) await _use(data?.text ?? '');
  }

  Future<void> _use(String text) async {
    final code = RemoteRadioCode.tryParse(text);
    if (code == null) {
      showInvalidQrSnackBar(context, context.l10n.remoteRadio_invalidCode);
      return;
    }
    final known = _store.pc(code.pcId) != null;
    final pc = RemotePc(
      id: code.pcId,
      name: code.name.isEmpty ? 'PC' : code.name,
      relayUrl: code.relayUrl,
    );
    RemoteRadioStore.pendingTokens[pc.id] = code.token;
    await _store.savePc(pc);
    if (!mounted) return;
    final error = await _connect(pc);
    // A PC that never let this phone in is no use in the list.
    if (error == RemoteRadioError.notApproved && !known) {
      RemoteRadioStore.pendingTokens.remove(pc.id);
      await _store.removePc(pc.id);
    }
    if (mounted) setState(() => _pcs = _store.loadPcs());
  }

  Future<RemoteRadioError?> _connect(RemotePc pc) async {
    final connector = context.read<MeshCoreConnector>();
    final l10n = context.l10n;
    setState(() => _connectingId = pc.id);
    RemoteRadioError? problem;
    String? message;
    try {
      if (connector.state != MeshCoreConnectionState.disconnected) {
        await connector.disconnect(manual: true);
      }
      await connector.connectTcp(
        host: remoteHostFor(pc.id),
        port: remoteRadioPort,
      );
      if (!mounted) return null;
      if (connector.isConnected) {
        navigateToMainAfterConnect(context);
        return null;
      }
    } on RemoteRadioException catch (e) {
      problem = e.error;
      message = switch (e.error) {
        RemoteRadioError.unreachable ||
        RemoteRadioError.unknownPc => l10n.remoteRadio_errorUnreachable,
        RemoteRadioError.notApproved => l10n.remoteRadio_errorNotApproved,
        RemoteRadioError.blocked => l10n.remoteRadio_errorBlocked,
        RemoteRadioError.busy => l10n.remoteRadio_errorBusy,
        RemoteRadioError.radio => l10n.remoteRadio_errorRadio,
      };
    } catch (_) {
      message = l10n.remoteRadio_errorNoAnswerFromRadio;
    }
    if (!mounted) return problem;
    setState(() => _connectingId = null);
    if (message != null) {
      showDismissibleSnackBar(
        context,
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
      );
    }
    return problem;
  }

  Future<void> _remove(RemotePc pc) async {
    final l10n = context.l10n;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.remoteRadio_removeTitle),
        content: Text(l10n.remoteRadio_removeBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.common_remove),
          ),
        ],
      ),
    );
    if (yes != true) return;
    await _store.removePc(pc.id);
    if (mounted) setState(() => _pcs = _store.loadPcs());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final busy = _connectingId != null;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && busy) {
          unawaited(context.read<MeshCoreConnector>().disconnect(manual: true));
        }
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: AdaptiveAppBarTitle(l10n.remoteRadio_title),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _pcs.isEmpty
                    ? EmptyState(
                        icon: Icons.home_outlined,
                        title: l10n.remoteRadio_title,
                        subtitle: l10n.remoteRadio_empty,
                      )
                    : ListView(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        children: [
                          for (final pc in _pcs)
                            MeshCard(
                              padding: EdgeInsets.zero,
                              onTap: busy ? null : () => _connect(pc),
                              child: ListTile(
                                leading: const Icon(Icons.computer),
                                title: Text(pc.name),
                                subtitle: Text(
                                  _connectingId == pc.id
                                      ? l10n.scanner_connecting
                                      : l10n.common_connect,
                                ),
                                trailing: _connectingId == pc.id
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : IconButton(
                                        tooltip: l10n.common_remove,
                                        icon: const Icon(Icons.delete_outline),
                                        onPressed: busy
                                            ? null
                                            : () => _remove(pc),
                                      ),
                              ),
                            ),
                        ],
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: FilledButton.icon(
                  onPressed: busy ? null : _scan,
                  icon: const Icon(Icons.qr_code_scanner),
                  label: Text(l10n.remoteRadio_scan),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextButton(
                  onPressed: busy ? null : _paste,
                  child: Text(l10n.remoteRadio_paste),
                ),
              ),
              if (widget.home)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: TextButton(
                    onPressed: busy
                        ? null
                        : () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const ConnectScreen(),
                            ),
                          ),
                    child: Text(l10n.remoteRadio_nearbyInstead),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RemoteRadioScanScreen extends StatelessWidget {
  const _RemoteRadioScanScreen();

  static bool _isCode(String data) => RemoteRadioCode.tryParse(data) != null;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: AdaptiveAppBarTitle(l10n.remoteRadio_scan),
      ),
      body: QrScannerWidget(
        onScanned: (data) => Navigator.of(context).pop(data),
        validator: _isCode,
        onValidationFailed: (_) =>
            showInvalidQrSnackBar(context, l10n.remoteRadio_invalidCode),
        instructions: l10n.remoteRadio_scanHint,
        themed: true,
      ),
    );
  }
}
