import '../../storage/prefs_manager.dart';
import '../../utils/platform_info.dart';
import 'remote_radio_store.dart';

/// LA8DKA fork: what this device is for, asked the first time the app opens.
enum StartChoice {
  /// The radio is connected here.
  local,

  /// A PC that shares its radio; the app opens on that page.
  share,

  /// A phone that uses the radio of a PC at home.
  remote;

  /// Not in backups: a phone's choice means nothing on a PC.
  static const String prefsKey = '${RemoteRadioStore.keyPrefix}start_choice';

  /// A PC with a radio can share it.
  static bool get canShare =>
      !canUseRemote && (PlatformInfo.isWindows || PlatformInfo.isLinux);

  static bool get canUseRemote => PlatformInfo.isMobile;

  /// Null until chosen. A choice this platform does not offer counts as
  /// [local].
  static StartChoice? load() {
    final saved = StartChoice.values
        .asNameMap()[PrefsManager.instance.getString(prefsKey)];
    return switch (saved) {
      StartChoice.share when !canShare => local,
      StartChoice.remote when !canUseRemote => local,
      _ => saved,
    };
  }

  Future<void> save() => PrefsManager.instance.setString(prefsKey, name);
}
