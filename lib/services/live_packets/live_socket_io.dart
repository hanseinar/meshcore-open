import 'dart:async';
import 'dart:io';

const bool liveSocketSupported = true;

/// Opens the socket and hands [onOpen] a function that closes it. The ping
/// makes a connection that died without a word end within a minute.
Future<Stream<dynamic>> openLiveSocket(
  Uri uri, {
  required void Function(void Function() close) onOpen,
}) async {
  final socket = await WebSocket.connect(uri.toString());
  socket.pingInterval = const Duration(seconds: 30);
  onOpen(() => unawaited(socket.close()));
  return socket;
}
