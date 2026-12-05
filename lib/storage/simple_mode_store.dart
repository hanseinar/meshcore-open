import 'dart:convert';

import 'prefs_manager.dart';

/// What Simple Mode shows for one radio: the contacts and group chats an
/// adult picked in Advanced Mode, and the two options.
class SimpleModeRadioConfig {
  /// Public key hex of the allowed contacts.
  final Set<String> contactKeys;

  /// [Channel.storageId] of the allowed group chats, so the choice follows a
  /// channel when it moves to another slot.
  final Set<String> channelIds;

  /// Lets the user find people who are not on the list.
  final bool freeSearch;

  /// Shows direct messages from people who are not on the list.
  final bool showUnknown;

  const SimpleModeRadioConfig({
    this.contactKeys = const {},
    this.channelIds = const {},
    this.freeSearch = false,
    this.showUnknown = false,
  });

  SimpleModeRadioConfig copyWith({
    Set<String>? contactKeys,
    Set<String>? channelIds,
    bool? freeSearch,
    bool? showUnknown,
  }) {
    return SimpleModeRadioConfig(
      contactKeys: contactKeys ?? this.contactKeys,
      channelIds: channelIds ?? this.channelIds,
      freeSearch: freeSearch ?? this.freeSearch,
      showUnknown: showUnknown ?? this.showUnknown,
    );
  }

  Map<String, dynamic> toJson() => {
    'contacts': contactKeys.toList()..sort(),
    'channels': channelIds.toList()..sort(),
    'freeSearch': freeSearch,
    'showUnknown': showUnknown,
  };

  static SimpleModeRadioConfig fromJson(Object? json) {
    if (json is! Map) return const SimpleModeRadioConfig();
    Set<String> strings(Object? value) =>
        value is List ? value.whereType<String>().toSet() : <String>{};
    return SimpleModeRadioConfig(
      contactKeys: strings(json['contacts']),
      channelIds: strings(json['channels']),
      freeSearch: json['freeSearch'] == true,
      showUnknown: json['showUnknown'] == true,
    );
  }
}

/// Saves the Simple Mode settings. The mode, the PIN, the text size and
/// whether first-time setup is done are global; the lists are per radio.
class SimpleModeStore {
  static const String _modeKey = 'simple_mode_enabled';
  static const String _pinKey = 'simple_mode_pin';
  static const String _setupDoneKey = 'simple_mode_setup_done';
  static const String _textSizeKey = 'simple_mode_text_size';
  static const String _radioPrefix = 'simple_mode_radio_';

  /// The PIN after install and after "Forgot the code?".
  static const String defaultPin = '123456';

  bool? loadSimpleMode() => PrefsManager.instance.getBool(_modeKey);

  Future<void> saveSimpleMode(bool value) =>
      PrefsManager.instance.setBool(_modeKey, value);

  String loadPin() {
    final pin = PrefsManager.instance.getString(_pinKey);
    return pin != null && isValidPin(pin) ? pin : defaultPin;
  }

  Future<void> savePin(String pin) =>
      PrefsManager.instance.setString(_pinKey, pin);

  Future<void> resetPin() => PrefsManager.instance.remove(_pinKey);

  bool loadSetupDone() => PrefsManager.instance.getBool(_setupDoneKey) ?? false;

  Future<void> saveSetupDone(bool value) =>
      PrefsManager.instance.setBool(_setupDoneKey, value);

  int loadTextSize() => PrefsManager.instance.getInt(_textSizeKey) ?? 0;

  Future<void> saveTextSize(int value) =>
      PrefsManager.instance.setInt(_textSizeKey, value);

  /// [radioKeyHex] is cut to its first 10 hex characters, like the other
  /// per-radio stores.
  SimpleModeRadioConfig loadRadio(String radioKeyHex) {
    final key = _radioKey(radioKeyHex);
    if (key == null) return const SimpleModeRadioConfig();
    final raw = PrefsManager.instance.getString(key);
    if (raw == null || raw.isEmpty) return const SimpleModeRadioConfig();
    try {
      return SimpleModeRadioConfig.fromJson(jsonDecode(raw));
    } catch (_) {
      return const SimpleModeRadioConfig();
    }
  }

  Future<void> saveRadio(String radioKeyHex, SimpleModeRadioConfig config) {
    final key = _radioKey(radioKeyHex);
    if (key == null) return Future<void>.value();
    return PrefsManager.instance.setString(key, jsonEncode(config.toJson()));
  }

  static String? _radioKey(String radioKeyHex) {
    if (radioKeyHex.length < 10) return null;
    return '$_radioPrefix${radioKeyHex.substring(0, 10).toLowerCase()}';
  }

  /// Six digits.
  static bool isValidPin(String pin) => RegExp(r'^[0-9]{6}$').hasMatch(pin);
}
