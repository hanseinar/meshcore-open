import 'dart:typed_data';

import 'remote_pipe.dart';

/// Web has no UDP sockets, and no TCP radios either.
class RemoteEndpoint {
  static Future<RemoteEndpoint> bind(Uint8List secret, {bool listen = false}) =>
      throw UnsupportedError('Remote radio is not supported on web.');

  static Future<String> network() async => '';

  String get id => '';
  String? get relayUrl => null;
  bool get online => false;
  Stream<void> get changes => const Stream<void>.empty();
  Future<RemoteConnection> connect(String id, String? relayUrl) =>
      throw UnsupportedError('Remote radio is not supported on web.');
  Future<RemotePipe?> accept() async => null;
  Future<void> close() async {}
}
