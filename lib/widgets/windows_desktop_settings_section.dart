// LA8DKA fork: the Windows section of App Settings. Shown on Windows only;
// the values live in the runner (see WindowsDesktopService).

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../services/windows_desktop_service.dart';

class WindowsDesktopSettingsSection extends StatefulWidget {
  /// Injected in tests.
  final WindowsDesktopService? service;

  const WindowsDesktopSettingsSection({super.key, this.service});

  @override
  State<WindowsDesktopSettingsSection> createState() =>
      _WindowsDesktopSettingsSectionState();
}

class _WindowsDesktopSettingsSectionState
    extends State<WindowsDesktopSettingsSection> {
  WindowsDesktopSettings? _settings;

  WindowsDesktopService get _service =>
      widget.service ?? WindowsDesktopService.instance;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final settings = await _service.getSettings();
    if (!mounted) return;
    setState(() => _settings = settings);
  }

  Future<void> _setCloseToTray(bool value) async {
    setState(() => _settings = WindowsDesktopSettings(closeToTray: value));
    await _service.setCloseToTray(value);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final settings = _settings;
    return Column(
      children: [
        SwitchListTile(
          key: const ValueKey('windows_close_to_tray'),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 4,
          ),
          secondary: const Icon(Icons.call_to_action_outlined, size: 24),
          title: Text(context.l10n.windows_closeToTray),
          subtitle: Text(context.l10n.windows_closeToTraySubtitle),
          value: settings?.closeToTray ?? true,
          onChanged: settings == null ? null : _setCloseToTray,
        ),
      ],
    );
  }
}
