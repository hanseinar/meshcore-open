import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

/// LA8DKA fork: a radio on a PC at home, reached from a phone over iroh.
///
/// The TCP transport takes [remoteHostFor] as its host, so reconnecting, the
/// background service and "last radio" work as for any TCP radio.
const String _hostPrefix = 'fjernradio:';

/// The port is part of the TCP API only; a remote radio has none.
const int remoteRadioPort = 1;

String remoteHostFor(String pcId) => '$_hostPrefix$pcId';

/// The PC's ID when [host] is a remote radio, otherwise null.
String? remotePcIdOf(String? host) =>
    host != null && host.startsWith(_hostPrefix)
    ? host.substring(_hostPrefix.length)
    : null;

Uint8List randomBytes(int length) {
  final random = Random.secure();
  return Uint8List.fromList(
    List<int>.generate(length, (_) => random.nextInt(256)),
  );
}

enum RemoteRadioError {
  /// The PC did not answer: off, asleep, or without internet.
  unreachable,

  /// The code was used, has expired, or was replaced by a newer one; or this
  /// phone was removed from the PC.
  notApproved,

  /// Blocked on the PC.
  blocked,

  /// Another phone is using the radio.
  busy,

  /// The PC answered but could not open its radio.
  radio,

  /// This phone has no record of the PC.
  unknownPc,
}

class RemoteRadioException implements Exception {
  const RemoteRadioException(this.error);

  final RemoteRadioError error;

  @override
  String toString() => 'Remote radio: ${error.name}';
}

/// What the QR code holds: where the PC is, and a one-time token that lets
/// the phone in the first time.
class RemoteRadioCode {
  const RemoteRadioCode({
    required this.pcId,
    required this.token,
    required this.name,
    this.relayUrl,
  });

  final String pcId;
  final String token;
  final String name;
  final String? relayUrl;

  static const String _scheme = 'mcfjernradio';

  String encode() => Uri(
    scheme: _scheme,
    host: 'v1',
    queryParameters: {'i': pcId, 't': token, 'n': name, 'r': ?relayUrl},
  ).toString();

  /// Returns null when [text] is not a code from this app.
  static RemoteRadioCode? tryParse(String text) {
    final uri = Uri.tryParse(text.trim());
    if (uri == null || uri.scheme != _scheme || uri.host != 'v1') return null;
    final Map<String, String> query;
    try {
      query = uri.queryParameters;
    } on FormatException {
      return null;
    }
    final id = query['i'] ?? '';
    final token = query['t'] ?? '';
    if (!RegExp(r'^[a-z0-9]{52}$').hasMatch(id) || token.length < 16) {
      return null;
    }
    final name = (query['n'] ?? '').trim();
    return RemoteRadioCode(
      pcId: id,
      token: token,
      name: name.length > 40 ? name.substring(0, 40) : name,
      relayUrl: query['r'],
    );
  }
}

/// A PC this phone has been paired with.
class RemotePc {
  const RemotePc({required this.id, required this.name, this.relayUrl});

  final String id;
  final String name;
  final String? relayUrl;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    if (relayUrl != null) 'relay': relayUrl,
  };

  static RemotePc? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final name = json['name'];
    final relay = json['relay'];
    if (id is! String || id.isEmpty) return null;
    return RemotePc(
      id: id,
      name: name is String ? name : '',
      relayUrl: relay is String ? relay : null,
    );
  }
}

/// A phone that has been let in on this PC.
class RemotePhone {
  const RemotePhone({
    required this.id,
    required this.name,
    this.blocked = false,
    this.lastSeen,
  });

  final String id;
  final String name;
  final bool blocked;
  final DateTime? lastSeen;

  RemotePhone copyWith({String? name, bool? blocked, DateTime? lastSeen}) =>
      RemotePhone(
        id: id,
        name: name ?? this.name,
        blocked: blocked ?? this.blocked,
        lastSeen: lastSeen ?? this.lastSeen,
      );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'blocked': blocked,
    if (lastSeen != null) 'lastSeen': lastSeen!.millisecondsSinceEpoch,
  };

  static RemotePhone? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final name = json['name'];
    final seen = json['lastSeen'];
    if (id is! String || id.isEmpty) return null;
    return RemotePhone(
      id: id,
      name: name is String ? name : '',
      // A damaged record must not let a blocked phone back in.
      blocked: json['blocked'] != false,
      lastSeen: seen is int ? DateTime.fromMillisecondsSinceEpoch(seen) : null,
    );
  }
}

/// The radio a PC shares: a serial port, or an address on the network.
class SharedRadio {
  const SharedRadio.usb(String this.usbPort) : host = null, port = null;
  const SharedRadio.tcp(String this.host, int this.port) : usbPort = null;

  final String? usbPort;
  final String? host;
  final int? port;

  Map<String, Object?> toJson() =>
      usbPort != null ? {'usb': usbPort} : {'host': host, 'port': port};

  static SharedRadio? fromJson(Object? json) {
    if (json is! Map) return null;
    final usb = json['usb'];
    if (usb is String && usb.isNotEmpty) return SharedRadio.usb(usb);
    final host = json['host'];
    final port = json['port'];
    return host is String && host.isNotEmpty && port is int
        ? SharedRadio.tcp(host, port)
        : null;
  }
}

/// Decides which phones may use the radio. No I/O, so it can be tested alone.
class RemoteAccess {
  RemoteAccess(Iterable<RemotePhone> phones) : _phones = [...phones];

  static const Duration codeLifetime = Duration(minutes: 10);
  static const int _maxWrongTokens = 5;

  final List<RemotePhone> _phones;
  String? _token;
  DateTime? _expires;
  int _wrongTokens = 0;

  List<RemotePhone> get phones => List.unmodifiable(_phones);

  DateTime? get codeExpires => _expires;

  /// A new one-time token. It replaces the one before.
  String newToken(DateTime now) {
    _wrongTokens = 0;
    _expires = now.add(codeLifetime);
    return _token = base64Url.encode(randomBytes(16)).replaceAll('=', '');
  }

  void cancelToken() {
    _token = null;
    _expires = null;
  }

  /// Null when phone [id] may use the radio. [newName] names a phone that
  /// gets in for the first time.
  RemoteRadioError? check(
    String id,
    String? token,
    DateTime now, {
    required String Function(int number) newName,
  }) {
    final index = _phones.indexWhere((p) => p.id == id);
    if (index >= 0) {
      if (_phones[index].blocked) return RemoteRadioError.blocked;
      // Scanning again from a known phone also uses up the code.
      if (token != null && token == _token) cancelToken();
      _phones[index] = _phones[index].copyWith(lastSeen: now);
      return null;
    }
    if (token == null || _token == null || !now.isBefore(_expires!)) {
      return RemoteRadioError.notApproved;
    }
    if (token != _token) {
      if (++_wrongTokens >= _maxWrongTokens) cancelToken();
      return RemoteRadioError.notApproved;
    }
    cancelToken();
    _phones.add(
      RemotePhone(id: id, name: newName(_phones.length + 1), lastSeen: now),
    );
    return null;
  }

  void update(RemotePhone phone) {
    final index = _phones.indexWhere((p) => p.id == phone.id);
    if (index >= 0) _phones[index] = phone;
  }

  void remove(String id) => _phones.removeWhere((p) => p.id == id);
}
