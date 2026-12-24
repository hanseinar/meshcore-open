import 'dart:convert';

import '../services/remote_radio/remote_radio_models.dart';
import 'last_radio_store.dart';
import 'prefs_manager.dart';

/// LA8DKA fork: radios this phone has used directly, over Bluetooth or the
/// network, to change between. Radios at home are in RemoteRadioStore.
class KnownRadiosStore {
  static const String prefsKey = 'known_radios';
  static const int _most = 12;

  static bool _belongs(LastRadio radio) =>
      (radio.canReconnectBle || radio.canReconnectTcp) &&
      remotePcIdOf(radio.tcpHost) == null;

  static bool isSame(LastRadio a, LastRadio b) =>
      a.publicKeyHex == b.publicKeyHex && a.transport == b.transport;

  List<LastRadio> load() {
    final raw = PrefsManager.instance.getString(prefsKey);
    if (raw == null) {
      // From before there was a list.
      final last = LastRadioStore().load();
      return last != null && _belongs(last) ? [last] : [];
    }
    try {
      final json = jsonDecode(raw);
      return json is List
          ? json.map(LastRadio.fromJson).nonNulls.where(_belongs).toList()
          : [];
    } on FormatException {
      return [];
    }
  }

  Future<void> remember(LastRadio radio) async {
    final radios = load();
    if (!_belongs(radio)) return _save(radios);
    // Keeps its place on the list.
    final index = radios.indexWhere((r) => isSame(r, radio));
    index < 0 ? radios.add(radio) : radios[index] = radio;
    if (radios.length > _most) radios.removeAt(0);
    await _save(radios);
  }

  Future<void> remove(LastRadio radio) =>
      _save([...load().where((r) => !isSame(r, radio))]);

  Future<void> _save(List<LastRadio> radios) => PrefsManager.instance.setString(
    prefsKey,
    jsonEncode([for (final r in radios) r.toJson()]),
  );
}
