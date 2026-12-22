// LA8DKA fork: Dart side of the Windows desktop integration in
// windows/runner/desktop_integration.cpp (tray icon, close to tray).
// Every call is a no-op on other platforms.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../utils/platform_info.dart';

/// Windows-only settings kept by the runner in the registry, because some of
/// them are needed before Dart starts.
class WindowsDesktopSettings {
  final bool closeToTray;

  const WindowsDesktopSettings({required this.closeToTray});

  factory WindowsDesktopSettings.fromMap(Map<Object?, Object?> map) {
    return WindowsDesktopSettings(closeToTray: map['closeToTray'] == true);
  }
}

class WindowsDesktopService {
  WindowsDesktopService._();

  static final WindowsDesktopService instance = WindowsDesktopService._();

  static const MethodChannel _channel = MethodChannel('no.la8dka/desktop');

  /// Whether this build runs on Windows, where the runner answers.
  bool get isAvailable => PlatformInfo.isWindows;

  String? _sentTexts;

  Future<WindowsDesktopSettings?> getSettings() async {
    if (!isAvailable) return null;
    final map = await _invoke<Map<Object?, Object?>>('getSettings');
    return map == null ? null : WindowsDesktopSettings.fromMap(map);
  }

  Future<void> setCloseToTray(bool value) =>
      _invoke<void>('setCloseToTray', value);

  /// Hides the window; the icon in the notification area brings it back.
  Future<void> hideWindow() => _invoke<void>('hideWindow');

  /// Sends the tray menu and hint texts in the app's language. Cheap to call
  /// on every build: it only sends when a text changed.
  void updateTexts(AppLocalizations l10n) {
    if (!isAvailable) return;
    final texts = <String, String>{
      'open': l10n.windows_trayOpen,
      'quit': l10n.windows_trayQuit,
      'hiddenTitle': l10n.windows_stillRunningTitle,
      'hiddenBody': l10n.windows_stillRunningBody,
    };
    final key = texts.values.join('\u0000');
    if (key == _sentTexts) return;
    _sentTexts = key;
    _invoke<void>('setTexts', texts);
  }

  Future<T?> _invoke<T>(String method, [Object? arguments]) async {
    if (!isAvailable) return null;
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on MissingPluginException {
      return null;
    } on PlatformException catch (e) {
      debugPrint('WindowsDesktopService.$method failed: $e');
      return null;
    }
  }
}
