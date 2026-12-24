import 'dart:convert';
import 'dart:typed_data';

import 'remote_radio_models.dart';

/// The way between a phone and a PC: directly, or through a relay.
class RemoteRoute {
  const RemoteRoute({required this.relay, required this.rtt, this.address});

  final bool relay;
  final Duration rtt;

  /// The other end's address on a direct way.
  final String? address;
}

/// One two-way byte stream between a phone and a PC. Both ends have proved
/// that they hold the key behind their ID, and everything is encrypted
/// between them.
abstract class RemotePipe {
  /// The other end's ID.
  String get peerId;

  /// How the two ends reach each other now, or null when not known.
  RemoteRoute? get route;

  /// The next bytes, or null at the end of the stream.
  Future<Uint8List?> read();

  Future<Uint8List> readExact(int length);

  Future<void> write(Uint8List data);

  /// Closes at once; data on its way may be lost.
  Future<void> close();

  /// Lets the last write arrive first.
  Future<void> closeAfterWrite();
}

/// The connection from a phone to a computer. Each pipe is one stream on it:
/// the radio in use, or a question about the radios.
abstract class RemoteConnection {
  bool get isClosed;

  /// A pipe whose [RemotePipe.close] leaves the connection open.
  RemotePipe open();

  Future<void> close();
}

/// The greeting before radio data: one JSON object each way, with its length
/// in two bytes in front.
Future<void> writeGreeting(RemotePipe pipe, Map<String, Object?> json) {
  final body = utf8.encode(jsonEncode(json));
  return pipe.write(
    Uint8List.fromList([body.length >> 8, body.length & 0xff, ...body]),
  );
}

const int _maxGreeting = 65535;

Future<Map<Object?, Object?>> readGreeting(RemotePipe pipe) async {
  final head = await pipe.readExact(2);
  final length = head[0] << 8 | head[1];
  if (length > _maxGreeting) throw const FormatException('Greeting too long');
  final json = jsonDecode(utf8.decode(await pipe.readExact(length)));
  if (json is! Map) throw const FormatException('Greeting is not an object');
  return json;
}

/// The phone's side: asks to use the radio, and throws
/// [RemoteRadioException] when the PC says no.
Future<void> askForRadio(RemotePipe pipe, String? token, {String? radio}) =>
    askRemote(pipe, {'v': 1, 'token': ?token, 'radio': ?radio});

/// Sends [question] and gives the answer, or throws [RemoteRadioException].
Future<Map<Object?, Object?>> askRemote(
  RemotePipe pipe,
  Map<String, Object?> question,
) async {
  await writeGreeting(pipe, question);
  final answer = await readGreeting(pipe);
  if (answer['ok'] == true) return answer;
  throw RemoteRadioException(
    RemoteRadioError.values.asNameMap()[answer['error']] ??
        RemoteRadioError.unreachable,
  );
}
