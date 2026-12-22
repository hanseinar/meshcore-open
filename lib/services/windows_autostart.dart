import 'dart:io';

/// LA8DKA fork: starts the program when the user signs in to Windows, through
/// the user's own Run key, which needs no administrator rights.
class WindowsAutostart {
  static const String _key =
      r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run';

  /// Makes the runner keep the window hidden (see windows/runner/main.cpp).
  static const String trayArgument = '--tray';

  /// The program's file name, so builds with another name don't share it.
  static final String _name = Platform.resolvedExecutable
      .split(r'\')
      .last
      .replaceAll('.exe', '');

  static Future<bool> isEnabled() async {
    final result = await Process.run('reg', ['query', _key, '/v', _name]);
    return result.exitCode == 0;
  }

  static Future<void> setEnabled(bool value) => Process.run('reg', [
    if (value) ...[
      'add',
      _key,
      '/v',
      _name,
      '/t',
      'REG_SZ',
      '/d',
      '"${Platform.resolvedExecutable}" $trayArgument',
      '/f',
    ] else ...[
      'delete',
      _key,
      '/v',
      _name,
      '/f',
    ],
  ]);

  /// A new version is often unzipped to another folder: point at this one.
  static Future<void> refresh() async {
    if (await isEnabled()) await setEnabled(true);
  }
}
