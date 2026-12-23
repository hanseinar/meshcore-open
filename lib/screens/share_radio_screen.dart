import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../connector/meshcore_connector.dart';
import '../helpers/snack_bar_builder.dart';
import '../l10n/l10n.dart';
import '../services/remote_radio/remote_radio_models.dart';
import '../services/remote_radio/remote_share_service.dart';
import '../services/remote_radio/start_choice.dart';
import '../services/windows_autostart.dart';
import '../services/windows_desktop_service.dart';
import '../theme/mesh_theme.dart';
import '../utils/main_navigation.dart';
import '../utils/platform_info.dart';
import '../utils/usb_port_labels.dart';
import '../widgets/adaptive_app_bar_title.dart';
import '../widgets/mesh_ui.dart';
import 'app_settings_screen.dart';

/// LA8DKA fork: lets approved phones use this PC's radio over the internet.
class ShareRadioScreen extends StatefulWidget {
  const ShareRadioScreen({super.key, this.service, this.home = false});

  /// The first page of a PC that is there to share its radio.
  final bool home;

  /// Injected in tests.
  final RemoteShareService? service;

  @override
  State<ShareRadioScreen> createState() => _ShareRadioScreenState();
}

class _ShareRadioScreenState extends State<ShareRadioScreen> {
  /// The dropdown's value for a radio on the network, not a port name.
  static const String _network = '';

  late final RemoteShareService _service =
      widget.service ?? RemoteShareService.instance;
  final TextEditingController _host = TextEditingController();
  final TextEditingController _port = TextEditingController(text: '5000');
  List<String> _ports = [];
  String? _choice;
  String? _hostError;
  String? _portError;
  bool _starting = false;
  bool? _autostart;
  bool? _closeToTray;

  /// Keeps the times in the status fresh while a phone is connected.
  late final Timer _ticker = Timer.periodic(const Duration(seconds: 2), (_) {
    if (mounted && _service.activePhoneId != null) setState(() {});
  });

  @override
  void initState() {
    super.initState();
    _ticker;
    final saved = _service.radio;
    if (saved != null) {
      _choice = saved.usbPort ?? _network;
      _host.text = saved.host ?? '';
      if (saved.port != null) _port.text = '${saved.port}';
    }
    unawaited(_loadPorts());
    if (PlatformInfo.isWindows) unawaited(_loadAutostart());
  }

  @override
  void dispose() {
    _ticker.cancel();
    _host.dispose();
    _port.dispose();
    super.dispose();
  }

  Future<void> _loadPorts() async {
    List<String> ports;
    try {
      ports = await context.read<MeshCoreConnector>().listUsbPorts();
    } catch (_) {
      ports = [];
    }
    if (!mounted) return;
    setState(() {
      _ports = ports;
      _choice ??= ports.isEmpty ? null : normalizeUsbPortName(ports.first);
    });
  }

  Future<void> _loadAutostart() async {
    final enabled = await WindowsAutostart.isEnabled();
    final settings = await WindowsDesktopService.instance.getSettings();
    if (!mounted) return;
    setState(() {
      _autostart = enabled;
      _closeToTray = settings?.closeToTray;
    });
  }

  SharedRadio? _chosenRadio() {
    final choice = _choice;
    if (choice == null) return null;
    if (choice != _network) return SharedRadio.usb(choice);
    final host = _host.text.trim();
    final port = int.tryParse(_port.text.trim());
    final portOk = port != null && port > 0 && port <= 65535;
    setState(() {
      _hostError = host.isEmpty ? context.l10n.tcpErrorHostRequired : null;
      _portError = portOk ? null : context.l10n.tcpErrorPortInvalid;
    });
    return host.isEmpty || !portOk ? null : SharedRadio.tcp(host, port);
  }

  Future<void> _setSharing(bool value) async {
    if (!value) return _service.stop();
    final radio = _chosenRadio();
    if (radio == null) return;
    final connector = context.read<MeshCoreConnector>();
    setState(() => _starting = true);
    try {
      // The radio takes one user at a time.
      if (connector.state != MeshCoreConnectionState.disconnected) {
        await connector.disconnect(manual: true);
      }
      await _service.start(radio);
      // From now on the program opens here, also after a restart.
      await StartChoice.share.save();
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  Future<void> _addPhone() async {
    final before = {for (final p in _service.phones) p.id};
    await showDialog<void>(
      context: context,
      builder: (_) => _CodeDialog(service: _service),
    );
    _service.cancelCode();
    if (!mounted) return;
    final added = _service.phones.where((p) => !before.contains(p.id));
    if (added.isEmpty) return;
    showDismissibleSnackBar(
      context,
      content: Text(context.l10n.shareRadio_phoneAdded(added.first.name)),
    );
  }

  Future<void> _rename(RemotePhone phone) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _RenameDialog(name: phone.name),
    );
    if (name != null && name.trim().isNotEmpty) {
      await _service.renamePhone(phone, name.trim());
    }
  }

  Future<void> _useHere() async {
    await _service.stop();
    await StartChoice.local.save();
    if (mounted) showMainHome(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: !widget.home,
        title: AdaptiveAppBarTitle(l10n.shareRadio_title),
        actions: [
          if (widget.home)
            IconButton(
              tooltip: l10n.settings_appSettings,
              icon: const Icon(Icons.settings),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AppSettingsScreen(),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: _service,
          builder: (context, _) => Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.only(top: 12, bottom: 32),
                children: [
                  _buildStatus(context),
                  if (_service.sharing) _buildDetails(context),
                  MeshCard(
                    padding: EdgeInsets.zero,
                    child: SwitchListTile(
                      key: const ValueKey('share_radio_switch'),
                      title: Text(l10n.shareRadio_switch),
                      subtitle: Text(l10n.shareRadio_switchHint),
                      value: _service.sharing,
                      onChanged:
                          _starting || (_choice == null && !_service.sharing)
                          ? null
                          : _setSharing,
                    ),
                  ),
                  SectionHeader(l10n.shareRadio_radio),
                  _buildRadio(context),
                  SectionHeader(l10n.shareRadio_phones),
                  _buildPhones(context),
                  if (_service.events.isNotEmpty) ...[
                    SectionHeader(l10n.shareRadio_events),
                    _buildEvents(context),
                  ],
                  if (_autostart != null) ...[
                    SectionHeader(l10n.shareRadio_background),
                    _buildBackground(context),
                  ],
                  if (widget.home)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: TextButton(
                        key: const ValueKey('share_radio_use_here'),
                        onPressed: _starting ? null : _useHere,
                        child: Text(l10n.shareRadio_useHere),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatus(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final active = _service.phones
        .where((p) => p.id == _service.activePhoneId)
        .firstOrNull;
    final (label, color, pulse) = !_service.sharing
        ? (l10n.shareRadio_statusOff, scheme.onSurfaceVariant, false)
        : active != null
        ? (l10n.shareRadio_statusInUse(active.name), MeshPalette.signal, false)
        : _service.online
        ? (l10n.shareRadio_statusReady, MeshPalette.signal, false)
        : (l10n.shareRadio_statusStarting, MeshPalette.warn, true);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatusChip(label: label, color: color, pulse: pulse),
          if (_service.sharing && _service.radioFailed)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.shareRadio_radioFailed,
                style: TextStyle(color: scheme.error),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDetails(BuildContext context) {
    final l10n = context.l10n;
    final phone = _service.phones
        .where((p) => p.id == _service.activePhoneId)
        .firstOrNull;
    final since = _service.activeSince;
    final route = _service.activeRoute;
    final heard = _service.radioLastHeard;
    return MeshCard(
      child: Column(
        children: [
          _StatusRow(
            l10n.shareRadio_internet,
            _service.online
                ? l10n.shareRadio_internetOn
                : l10n.shareRadio_internetOff,
          ),
          _StatusRow(
            l10n.shareRadio_phoneLabel,
            phone == null
                ? l10n.shareRadio_phoneNone
                : since == null
                ? phone.name
                : l10n.shareRadio_phoneSince(phone.name, _time(since)),
          ),
          if (route != null)
            _StatusRow(
              l10n.shareRadio_route,
              route.relay
                  ? l10n.shareRadio_routeRelay(route.rtt.inMilliseconds)
                  : l10n.shareRadio_routeDirect(
                      route.address ?? '?',
                      route.rtt.inMilliseconds,
                    ),
            ),
          _StatusRow(
            l10n.shareRadio_radio,
            _service.radioFailed
                ? l10n.shareRadio_radioNoAnswer
                : since == null
                ? l10n.shareRadio_radioIdle
                : heard == null
                ? l10n.shareRadio_radioSilent
                : l10n.shareRadio_radioHeard(_time(heard)),
          ),
        ],
      ),
    );
  }

  Widget _buildEvents(BuildContext context) => MeshCard(
    child: Column(
      children: [
        for (final event in _service.events.take(8))
          _StatusRow(_time(event.time), _describeEvent(context, event)),
      ],
    ),
  );

  String _describeEvent(BuildContext context, ShareEvent event) {
    final l10n = context.l10n;
    final phone = event.phone ?? l10n.shareRadio_unknownPhone;
    return switch (event.type) {
      ShareEventType.online => l10n.shareRadio_eventOnline,
      ShareEventType.offline => l10n.shareRadio_eventOffline,
      ShareEventType.phoneConnected => l10n.shareRadio_eventConnected(phone),
      ShareEventType.phoneDisconnected => l10n.shareRadio_eventDisconnected(
        phone,
      ),
      ShareEventType.radioFailed => l10n.shareRadio_eventRadioFailed,
      ShareEventType.radioLost => l10n.shareRadio_eventRadioLost,
      ShareEventType.phoneRefused => switch (event.error) {
        RemoteRadioError.blocked => l10n.shareRadio_eventBlocked(phone),
        RemoteRadioError.busy => l10n.shareRadio_eventBusy(phone),
        _ => l10n.shareRadio_eventNotPaired,
      },
    };
  }

  /// The time, with seconds, and the date when it is not today.
  String _time(DateTime time) {
    String two(int n) => n.toString().padLeft(2, '0');
    final clock = '${two(time.hour)}:${two(time.minute)}:${two(time.second)}';
    return DateUtils.isSameDay(time, DateTime.now())
        ? clock
        : '${MaterialLocalizations.of(context).formatShortMonthDay(time)} $clock';
  }

  Widget _buildBackground(BuildContext context) {
    final l10n = context.l10n;
    final closeToTray = _closeToTray ?? true;
    return MeshCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            title: Text(l10n.shareRadio_startWithWindows),
            subtitle: Text(l10n.shareRadio_startWithWindowsHint),
            value: _autostart!,
            onChanged: (value) async {
              await WindowsAutostart.setEnabled(value);
              await _loadAutostart();
            },
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: Text(l10n.windows_closeToTray),
            subtitle: Text(l10n.shareRadio_closeToTrayHint),
            value: closeToTray,
            onChanged: (value) async {
              await WindowsDesktopService.instance.setCloseToTray(value);
              await _loadAutostart();
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.call_received),
            title: Text(l10n.shareRadio_hideNow),
            onTap: WindowsDesktopService.instance.hideWindow,
          ),
        ],
      ),
    );
  }

  Widget _buildRadio(BuildContext context) {
    final l10n = context.l10n;
    final locked = _service.sharing || _starting;
    final names = {for (final p in _ports) normalizeUsbPortName(p): p};
    final choice = _choice;
    return MeshCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: ValueKey('share_radio_port $choice ${names.length}'),
                  initialValue: choice,
                  isExpanded: true,
                  hint: Text(l10n.shareRadio_noPort),
                  items: [
                    for (final MapEntry(key: name, value: label)
                        in names.entries)
                      DropdownMenuItem(
                        value: name,
                        child: Text(
                          '${friendlyUsbPortName(label)} ($name)',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    // The saved port, while its radio is unplugged.
                    if (choice != null &&
                        choice != _network &&
                        !names.containsKey(choice))
                      DropdownMenuItem(value: choice, child: Text(choice)),
                    DropdownMenuItem(
                      value: _network,
                      child: Text(l10n.shareRadio_radioNetwork),
                    ),
                  ],
                  onChanged: locked
                      ? null
                      : (value) => setState(() => _choice = value),
                ),
              ),
              IconButton(
                tooltip: l10n.shareRadio_refresh,
                icon: const Icon(Icons.refresh),
                onPressed: locked ? null : _loadPorts,
              ),
            ],
          ),
          if (choice == _network) ...[
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('share_radio_host'),
              controller: _host,
              enabled: !locked,
              decoration: InputDecoration(
                labelText: l10n.tcpHostLabel,
                hintText: l10n.tcpHostHint,
                errorText: _hostError,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _port,
              enabled: !locked,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.tcpPortLabel,
                errorText: _portError,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPhones(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_service.phones.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(l10n.shareRadio_noPhones),
          ),
        for (final phone in _service.phones)
          MeshCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: Icon(phone.blocked ? Icons.block : Icons.smartphone),
              title: Text(phone.name),
              subtitle: Text(_describe(context, phone)),
              trailing: PopupMenuButton<VoidCallback>(
                onSelected: (action) => action(),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: () => _rename(phone),
                    child: Text(l10n.shareRadio_rename),
                  ),
                  PopupMenuItem(
                    value: () => _service.setBlocked(phone, !phone.blocked),
                    child: Text(
                      phone.blocked
                          ? l10n.shareRadio_unblock
                          : l10n.shareRadio_block,
                    ),
                  ),
                  PopupMenuItem(
                    value: () => _service.removePhone(phone),
                    child: Text(l10n.common_remove),
                  ),
                ],
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton.icon(
            key: const ValueKey('share_radio_add_phone'),
            onPressed: _service.online ? _addPhone : null,
            icon: const Icon(Icons.qr_code),
            label: Text(l10n.shareRadio_addPhone),
          ),
        ),
      ],
    );
  }

  String _describe(BuildContext context, RemotePhone phone) {
    final l10n = context.l10n;
    if (phone.blocked) return l10n.shareRadio_blocked;
    if (phone.id == _service.activePhoneId) {
      return l10n.shareRadio_connectedNow;
    }
    final seen = phone.lastSeen;
    if (seen == null) return '';
    final material = MaterialLocalizations.of(context);
    return l10n.shareRadio_lastSeen(
      '${material.formatShortDate(seen)} '
      '${material.formatTimeOfDay(TimeOfDay.fromDateTime(seen), alwaysUse24HourFormat: true)}',
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 5,
            child: Text(value, style: theme.textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

/// Shows the code, and closes by itself when a phone has used it.
class _CodeDialog extends StatefulWidget {
  const _CodeDialog({required this.service});

  final RemoteShareService service;

  @override
  State<_CodeDialog> createState() => _CodeDialogState();
}

class _CodeDialogState extends State<_CodeDialog> {
  RemoteRadioCode? _code;
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    widget.service.addListener(_changed);
    // Making the code notifies listeners, which must wait for this build.
    WidgetsBinding.instance.addPostFrameCallback((_) => _newCode());
    _clock = Timer.periodic(const Duration(seconds: 5), (_) {
      if (_expired) setState(() {});
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    widget.service.removeListener(_changed);
    super.dispose();
  }

  bool get _expired {
    final expires = widget.service.codeExpires;
    return expires != null && !DateTime.now().isBefore(expires);
  }

  void _changed() {
    if (!mounted || _code == null || widget.service.codeExpires != null) return;
    // Used up: by a phone, or by too many wrong guesses.
    widget.service.removeListener(_changed);
    Navigator.of(context).pop();
  }

  void _newCode() {
    if (!mounted) return;
    final code = widget.service.newCode(
      pcName: Platform.localHostname,
      phoneLabel: context.l10n.shareRadio_phoneLabel,
    );
    setState(() => _code = code);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final code = _code?.encode();
    final expired = _expired;
    return AlertDialog(
      title: Text(l10n.shareRadio_addPhone),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 300,
              child: code == null || expired
                  ? Center(
                      child: Text(
                        expired
                            ? l10n.shareRadio_codeExpired
                            : l10n.shareRadio_statusStarting,
                      ),
                    )
                  : QrImageView(
                      data: code,
                      // Always dark on light, which every camera reads.
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.all(16),
                    ),
            ),
            const SizedBox(height: 12),
            Text(l10n.shareRadio_codeHint, textAlign: TextAlign.center),
          ],
        ),
      ),
      actions: [
        if (code == null || expired)
          TextButton(onPressed: _newCode, child: Text(l10n.shareRadio_newCode))
        else
          TextButton(
            onPressed: () => Clipboard.setData(ClipboardData(text: code)),
            child: Text(l10n.shareRadio_copyCode),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.common_close),
        ),
      ],
    );
  }
}

class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.name});

  final String name;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.name,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.shareRadio_rename),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 40,
        onSubmitted: (value) => Navigator.of(context).pop(value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.common_cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(l10n.common_save),
        ),
      ],
    );
  }
}
