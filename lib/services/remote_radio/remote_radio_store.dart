import 'dart:convert';
import 'dart:typed_data';

import '../../storage/prefs_manager.dart';
import 'remote_radio_models.dart';

/// Keys and pairings for remote radios. All keys start with [keyPrefix], which
/// BackupService leaves out: whoever holds the secret keys is the phone or PC.
class RemoteRadioStore {
  static const String keyPrefix = 'remote_radio_';

  static const String _phoneSecret = '${keyPrefix}phone_secret';
  static const String _pcSecret = '${keyPrefix}pc_secret';
  static const String _pcs = '${keyPrefix}pcs';
  static const String _phones = '${keyPrefix}phones';
  static const String _shared = '${keyPrefix}shared';
  static const String _sharing = '${keyPrefix}sharing';

  /// Tokens of codes scanned but not used yet, by PC ID. Never saved.
  static final Map<String, String> pendingTokens = {};

  Future<Uint8List> phoneSecret() => _secret(_phoneSecret);

  Future<Uint8List> pcSecret() => _secret(_pcSecret);

  Future<Uint8List> _secret(String key) async {
    final saved = PrefsManager.instance.getString(key);
    if (saved != null) return base64Decode(saved);
    final secret = randomBytes(32);
    await PrefsManager.instance.setString(key, base64Encode(secret));
    return secret;
  }

  List<RemotePc> loadPcs() => _loadList(_pcs, RemotePc.fromJson);

  RemotePc? pc(String id) => loadPcs().where((p) => p.id == id).firstOrNull;

  /// Keeps its place on the list, so nothing moves under a finger.
  Future<void> savePc(RemotePc pc) {
    final pcs = loadPcs();
    final index = pcs.indexWhere((p) => p.id == pc.id);
    index < 0 ? pcs.add(pc) : pcs[index] = pc;
    return _save(_pcs, [for (final p in pcs) p.toJson()]);
  }

  /// What a remote radio is called on its PC, or null when [host] is none.
  String? nameOf(String? host) {
    final pc = this.pc(remotePcIdOf(host) ?? '');
    if (pc == null) return null;
    final id = remoteRadioIdOf(host) ?? pc.id;
    return pc.radios?.where((r) => r.id == id).firstOrNull?.name ??
        (pc.radios?.length == 1 ? pc.radios!.single.name : pc.name);
  }

  Future<void> removePc(String id) => _save(_pcs, [
    for (final p in loadPcs())
      if (p.id != id) p.toJson(),
  ]);

  List<RemotePhone> loadPhones() => _loadList(_phones, RemotePhone.fromJson);

  Future<void> savePhones(List<RemotePhone> phones) =>
      _save(_phones, [for (final p in phones) p.toJson()]);

  SharedRadio? loadSharedRadio() => SharedRadio.fromJson(_decode(_shared));

  Future<void> saveSharedRadio(SharedRadio radio) =>
      _save(_shared, radio.toJson());

  bool get sharing => PrefsManager.instance.getBool(_sharing) ?? false;

  Future<void> setSharing(bool value) =>
      PrefsManager.instance.setBool(_sharing, value);

  static List<T> _loadList<T extends Object>(
    String key,
    T? Function(Object?) parse,
  ) {
    final json = _decode(key);
    return json is List ? json.map(parse).nonNulls.toList() : [];
  }

  static Object? _decode(String key) {
    final raw = PrefsManager.instance.getString(key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw);
    } on FormatException {
      return null;
    }
  }

  static Future<void> _save(String key, Object value) =>
      PrefsManager.instance.setString(key, jsonEncode(value));
}
