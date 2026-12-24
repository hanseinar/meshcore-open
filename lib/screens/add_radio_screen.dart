import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../l10n/l10n.dart';
import '../services/remote_radio/remote_links.dart';
import '../services/remote_radio/remote_radio_models.dart';
import '../services/remote_radio/remote_radio_store.dart';
import '../widgets/adaptive_app_bar_title.dart';
import '../widgets/qr_scanner_widget.dart';
import 'connect_screen.dart';
import 'radios_screen.dart';

/// The radio to change to when [AddRadioScreen] closes.
class AddedRadio {
  const AddedRadio(this.pcId, [this.radioId]);

  final String pcId;
  final String? radioId;
}

/// Asks for one line of text. [check] gives what is wrong with it, if any.
Future<String?> askText(
  BuildContext context, {
  required String title,
  String initial = '',
  String? message,
  String? hint,
  String? error,
  bool digits = false,
  int? length,
  required String? Function(String text) check,
}) => showDialog<String>(
  context: context,
  builder: (_) => _TextDialog(
    title: title,
    initial: initial,
    message: message,
    hint: hint,
    error: error,
    digits: digits,
    length: length,
    check: check,
  ),
);

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.initial,
    required this.message,
    required this.hint,
    required this.error,
    required this.digits,
    required this.length,
    required this.check,
  });

  final String title;
  final String initial;
  final String? message;
  final String? hint;
  final String? error;
  final bool digits;
  final int? length;
  final String? Function(String text) check;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final TextEditingController _text = TextEditingController(
    text: widget.initial,
  );
  late String? _error = widget.error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _text.text.trim();
    final error = widget.check(text);
    if (error != null) return setState(() => _error = error);
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.message != null) Text(widget.message!),
        TextField(
          controller: _text,
          autofocus: true,
          keyboardType: widget.digits ? TextInputType.number : null,
          inputFormatters: [
            if (widget.digits) FilteringTextInputFormatter.digitsOnly,
            if (widget.length != null)
              LengthLimitingTextInputFormatter(widget.length),
          ],
          decoration: InputDecoration(
            hintText: widget.hint,
            errorText: _error == '' ? null : _error,
            errorMaxLines: 3,
          ),
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          onSubmitted: (_) => _submit(),
        ),
      ],
    ),
    scrollable: true,
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.l10n.common_cancel),
      ),
      FilledButton(onPressed: _submit, child: Text(context.l10n.common_ok)),
    ],
  );
}

/// LA8DKA fork: radios the PCs at home have found, and the other ways to get
/// a radio on the list.
class AddRadioScreen extends StatefulWidget {
  const AddRadioScreen({super.key});

  @override
  State<AddRadioScreen> createState() => _AddRadioScreenState();
}

class _AddRadioScreenState extends State<AddRadioScreen> {
  final RemoteRadioStore _store = RemoteRadioStore();
  late List<RemotePc> _pcs = _store.loadPcs();
  final List<(RemotePc, FoundRadio)> _found = [];
  final List<String> _problems = [];
  bool _searching = false;

  /// What is being added now.
  String? _adding;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _search());
  }

  Future<void> _search() async {
    if (!mounted || _pcs.isEmpty || _searching) return;
    final l10n = context.l10n;
    setState(() {
      _searching = true;
      _found.clear();
      _problems.clear();
    });
    await Future.wait([
      for (final pc in _pcs)
        () async {
          try {
            final found = await RemoteLinks.instance.find(pc);
            _found.addAll([for (final radio in found) (pc, radio)]);
          } on RemoteRadioException catch (e) {
            _problems.add(remoteRadioProblem(l10n, e.error, pc.name));
          }
        }(),
    ]);
    if (mounted) setState(() => _searching = false);
  }

  Future<void> _addFound(RemotePc pc, FoundRadio radio) async {
    final l10n = context.l10n;
    String? pin;
    String? error;
    while (true) {
      if (radio.kind == FoundRadio.bluetooth) {
        pin = await askText(
          context,
          title: l10n.radios_pin,
          message: radio.name,
          initial: error == null ? '123456' : '',
          hint: '123456',
          error: error,
          digits: true,
          length: 6,
          check: (text) => text.length == 6 ? null : l10n.radios_pinInvalid,
        );
        if (pin == null || !mounted) return;
      }
      final problem = await _add(pc, radio, pin);
      if (!mounted || problem == null) return;
      if (problem != RemoteRadioError.pin) {
        return setState(() => _problems.add(_explain(problem, pc)));
      }
      error = l10n.radios_pinWrong;
    }
  }

  String _explain(RemoteRadioError error, RemotePc pc) =>
      error == RemoteRadioError.radio
      ? context.l10n.radios_addFailed
      : remoteRadioProblem(context.l10n, error, pc.name);

  /// Null when it was added, and this page has closed.
  Future<RemoteRadioError?> _add(
    RemotePc pc,
    FoundRadio radio,
    String? pin,
  ) async {
    setState(() {
      _adding = radio.name;
      _problems.clear();
    });
    try {
      final id = await RemoteLinks.instance.add(pc, radio, pin: pin);
      if (mounted) Navigator.of(context).pop(AddedRadio(pc.id, id));
      return null;
    } on RemoteRadioException catch (e) {
      if (mounted) setState(() => _adding = null);
      return e.error;
    }
  }

  static final RegExp _address = RegExp(r'^[^\s:]+:\d{1,5}$');

  Future<void> _addAddress() async {
    final l10n = context.l10n;
    final pc = _pcs.length == 1 ? _pcs.single : await _choosePc();
    if (pc == null || !mounted) return;
    var text = '';
    String? error;
    while (true) {
      final address = await askText(
        context,
        title: l10n.radios_address,
        initial: text,
        hint: '192.168.0.42:5002',
        error: error,
        check: (text) =>
            _address.hasMatch(text) ? null : l10n.radios_addressInvalid,
      );
      if (address == null || !mounted) return;
      text = address;
      final problem = await _add(
        pc,
        FoundRadio(kind: FoundRadio.network, address: address, name: address),
        null,
      );
      if (!mounted || problem == null) return;
      error = problem == RemoteRadioError.bad
          ? l10n.radios_addressInvalid
          : remoteRadioProblem(l10n, problem, pc.name);
    }
  }

  Future<RemotePc?> _choosePc() => showDialog<RemotePc>(
    context: context,
    builder: (context) => SimpleDialog(
      children: [
        for (final pc in _pcs)
          SimpleDialogOption(
            onPressed: () => Navigator.of(context).pop(pc),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(pc.name),
            ),
          ),
      ],
    ),
  );

  Future<void> _newComputer() async {
    final text = await Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (_) => const ScanCodeScreen()));
    if (text == null || !mounted) return;
    final l10n = context.l10n;
    final code = RemoteRadioCode.tryParse(text);
    if (code == null) {
      return showInvalidQrSnackBar(context, l10n.remoteRadio_invalidCode);
    }
    final known = _store.pc(code.pcId);
    var pc = RemotePc(
      id: code.pcId,
      name: code.name.isEmpty ? 'PC' : code.name,
      relayUrl: code.relayUrl,
      radios: known?.radios,
    );
    RemoteRadioStore.pendingTokens[pc.id] = code.token;
    await _store.savePc(pc);
    if (!mounted) return;
    setState(() {
      _adding = pc.name;
      _problems.clear();
    });
    try {
      pc = await RemoteLinks.instance.refresh(pc);
    } on RemoteRadioException catch (e) {
      // A PC that never let this phone in is no use on the list.
      if (known == null) {
        RemoteRadioStore.pendingTokens.remove(pc.id);
        await _store.removePc(pc.id);
      }
      if (!mounted) return;
      return setState(() {
        _adding = null;
        _problems.add(remoteRadioProblem(l10n, e.error, pc.name));
      });
    }
    if (!mounted) return;
    final radios = pc.radios;
    if (radios == null || radios.length == 1) {
      // Only one to choose from.
      return Navigator.of(
        context,
      ).pop(AddedRadio(pc.id, radios?.single.id));
    }
    if (radios.isNotEmpty) return Navigator.of(context).pop();
    // The next step is its first radio.
    setState(() {
      _adding = null;
      _pcs = _store.loadPcs();
    });
    await _search();
  }

  Future<void> _nearby() async {
    final connector = context.read<MeshCoreConnector>();
    final had = connector.isConnected;
    if (had) await connector.disconnect(manual: true);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ConnectScreen()),
    );
    // Nothing chosen: back to the radio that was in use.
    if (had && connector.state == MeshCoreConnectionState.disconnected) {
      await connector.reconnectToLastRadio();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final adding = _adding;
    return Scaffold(
      appBar: AppBar(title: AdaptiveAppBarTitle(l10n.radios_add)),
      body: SafeArea(
        top: false,
        child: adding != null
            ? Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 24),
                      Text(
                        l10n.radios_adding(adding),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(l10n.radios_addingHint, textAlign: TextAlign.center),
                    ],
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  for (final problem in _problems)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                      child: Text(
                        problem,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  if (_searching)
                    ListTile(
                      minTileHeight: 60,
                      leading: const SizedBox.square(
                        dimension: 24,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                      title: Text(l10n.radios_searching),
                    ),
                  for (final (pc, radio) in _found)
                    ListTile(
                      key: ValueKey('found_${radio.address}'),
                      minTileHeight: 60,
                      leading: const Icon(Icons.home_outlined),
                      title: Text(radio.name),
                      subtitle: _pcs.length > 1 ? Text(pc.name) : null,
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _searching ? null : () => _addFound(pc, radio),
                    ),
                  if (_pcs.isNotEmpty && !_searching) ...[
                    if (_found.isEmpty && _problems.isEmpty)
                      ListTile(
                        minTileHeight: 60,
                        leading: const Icon(Icons.home_outlined),
                        title: Text(l10n.radios_noneFound),
                      ),
                    ListTile(
                      minTileHeight: 60,
                      leading: const Icon(Icons.refresh),
                      title: Text(l10n.radios_searchAgain),
                      onTap: _search,
                    ),
                  ],
                  if (_pcs.isNotEmpty) ...[
                    const Divider(),
                    ListTile(
                      key: const ValueKey('add_address'),
                      minTileHeight: 60,
                      leading: const Icon(Icons.lan_outlined),
                      title: Text(l10n.radios_address),
                      onTap: _searching ? null : _addAddress,
                    ),
                  ],
                  ListTile(
                    key: const ValueKey('add_computer'),
                    minTileHeight: 60,
                    leading: const Icon(Icons.qr_code_scanner),
                    title: Text(l10n.radios_newComputer),
                    subtitle: Text(l10n.radios_newComputerHint),
                    onTap: _newComputer,
                  ),
                  ListTile(
                    key: const ValueKey('add_nearby'),
                    minTileHeight: 60,
                    leading: const Icon(Icons.bluetooth),
                    title: Text(l10n.radios_nearby),
                    onTap: _nearby,
                  ),
                ],
              ),
      ),
    );
  }
}

/// Gives the text of a code from a PC, scanned or pasted.
class ScanCodeScreen extends StatelessWidget {
  const ScanCodeScreen({super.key});

  static bool _isCode(String data) => RemoteRadioCode.tryParse(data) != null;

  Future<void> _paste(BuildContext context) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (context.mounted) Navigator.of(context).pop(data?.text ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: AdaptiveAppBarTitle(l10n.remoteRadio_scan),
        actions: [
          IconButton(
            icon: const Icon(Icons.content_paste),
            tooltip: l10n.remoteRadio_paste,
            onPressed: () => _paste(context),
          ),
        ],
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
