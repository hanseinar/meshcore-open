import 'dart:async';
import 'dart:typed_data';

import 'package:iroh_flutter/iroh_flutter.dart';

import 'remote_pipe.dart';

/// The only file that uses iroh, so the package can be replaced here.
class RemoteEndpoint {
  RemoteEndpoint._(this._endpoint) {
    _subscriptions.add(_endpoint.watchAddr().listen((_) => _notify()));
    _subscriptions.add(
      _endpoint.homeRelayStatus().listen((relays) {
        _online = relays.any((r) => r.connected);
        _notify();
      }),
    );
  }

  static const String _protocol = 'la8dka/fjernradio/1';

  final Endpoint _endpoint;
  final StreamController<void> _changes = StreamController<void>.broadcast();
  final List<StreamSubscription<Object?>> _subscriptions = [];
  bool _online = false;

  static Future<RemoteEndpoint> bind(
    Uint8List secret, {
    bool listen = false,
  }) async {
    await Iroh.init();
    return RemoteEndpoint._(
      await Endpoint.bind(
        secretKey: SecretKey.fromBytes(secret),
        alpns: [if (listen) _protocol.codeUnits],
      ),
    );
  }

  String get id => _endpoint.addr.id.toZ32();

  String? get relayUrl => _endpoint.addr.relayUrls.firstOrNull?.value;

  /// Whether a relay is connected, so phones outside the home can get here.
  bool get online => _online;

  /// Fires when [online] or [relayUrl] may have changed.
  Stream<void> get changes => _changes.stream;

  void _notify() {
    if (!_changes.isClosed) _changes.add(null);
  }

  Future<RemotePipe> connect(String id, String? relayUrl) async {
    final connection = await _endpoint.connect(
      EndpointAddr(
        PublicKey.fromZ32(id),
        relayUrls: [if (relayUrl != null) RelayUrl.parse(relayUrl)],
      ),
      _protocol.codeUnits,
    );
    return _IrohPipe(connection, connection.openBi());
  }

  /// The next phone, or null when closed.
  Future<RemotePipe?> accept() async {
    while (!_endpoint.isClosed) {
      try {
        final connection = await _endpoint.accept();
        if (connection == null) return null;
        return _IrohPipe(connection, connection.acceptBi());
      } on IrohException {
        // Not a valid attempt. Late answers from relays end up here too.
      }
    }
    return null;
  }

  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _changes.close();
    await _endpoint.close();
  }
}

class _IrohPipe implements RemotePipe {
  _IrohPipe(this._connection, this._streams) {
    // The error reaches whoever reads or writes; nobody may do so.
    _streams.ignore();
  }

  final Connection _connection;
  final Future<(SendStream, RecvStream)> _streams;

  @override
  String get peerId => _connection.remoteId.toZ32();

  @override
  RemoteRoute? get route {
    final paths = _connection.paths;
    final path =
        paths.where((p) => p.isSelected).firstOrNull ?? paths.firstOrNull;
    if (path == null) return null;
    return RemoteRoute(
      relay: path.isRelay,
      rtt: path.rtt,
      address: path.isRelay ? null : _ipPattern.stringMatch(path.remoteAddr),
    );
  }

  /// iroh gives the address as debug text only.
  static final RegExp _ipPattern = RegExp(
    r'\d{1,3}(\.\d{1,3}){3}|(?<=\[)[0-9a-fA-F:]+(?=\])',
  );

  @override
  Future<Uint8List?> read() async => (await _streams).$2.read(4096);

  @override
  Future<Uint8List> readExact(int length) async =>
      (await _streams).$2.readExact(length);

  @override
  Future<void> write(Uint8List data) async =>
      (await _streams).$1.writeAll(data);

  @override
  Future<void> close() async => _connection.close();

  @override
  Future<void> closeAfterWrite() async {
    try {
      await (await _streams).$1.finish();
      await Future<void>.delayed(const Duration(seconds: 1));
    } on IrohException {
      // Gone already.
    }
    _connection.close();
  }
}
