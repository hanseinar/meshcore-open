// Not part of `flutter test`: needs the internet and iroh's library
// (`dart run iroh_quic:setup`). Run with `flutter test test_net`.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/services/remote_radio/remote_radio_models.dart';
import 'package:meshcore_open/services/remote_radio/remote_radio_store.dart';
import 'package:meshcore_open/services/remote_radio/remote_share_service.dart';
import 'package:meshcore_open/services/tcp_transport_service.dart';
import 'package:meshcore_open/services/usb_serial_frame_codec.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Answers every frame with the same payload.
Future<ServerSocket> _startRadio() async {
  final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  server.listen((socket) {
    final decoder = UsbSerialFrameDecoder();
    socket.listen((data) {
      for (final packet in decoder.ingest(data)) {
        final length = packet.payload.length;
        socket.add([
          usbSerialRxFrameStart,
          length & 0xff,
          length >> 8,
          ...packet.payload,
        ]);
      }
    }, onError: (_) {});
  });
  return server;
}

Matcher _fails(RemoteRadioError error) =>
    throwsA(isA<RemoteRadioException>().having((e) => e.error, 'error', error));

void main() {
  test('pair, talk, come back, and be blocked', () async {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    await PrefsManager.initialize();
    final radio = await _startRadio();
    final pc = RemoteShareService();
    await pc.start(SharedRadio.tcp('127.0.0.1', radio.port));
    while (!pc.online) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }

    final code = RemoteRadioCode.tryParse(
      pc.newCode(pcName: 'Test PC', phoneLabel: 'Phone')!.encode(),
    )!;
    final store = RemoteRadioStore();
    await store.savePc(
      RemotePc(id: code.pcId, name: code.name, relayUrl: code.relayUrl),
    );
    final phone = TcpTransportService();
    final host = remoteHostFor(code.pcId);
    Future<void> connect() async {
      final clock = Stopwatch()..start();
      await phone.connect(host: host, port: remoteRadioPort);
      stdout.writeln('RESULT connected in ${clock.elapsedMilliseconds} ms');
    }

    // Not paired yet.
    await expectLater(connect(), _fails(RemoteRadioError.notApproved));

    RemoteRadioStore.pendingTokens[code.pcId] = code.token;
    await connect();
    expect(phone.activeEndpoint, 'Test PC');
    expect(pc.phones.single.name, 'Phone 1');
    final frames = StreamIterator(phone.frameStream);
    for (var i = 0; i < 50; i++) {
      final payload = Uint8List.fromList(List.filled(150, i));
      final next = frames.moveNext();
      await phone.write(payload);
      expect(await next, isTrue);
      expect(frames.current, payload);
    }
    await frames.cancel();
    await phone.disconnect();

    // Later connections need no code.
    await connect();
    final lost = expectLater(phone.frameStream, emitsError(anything));
    await pc.setBlocked(pc.phones.single, true);
    await lost;
    while (phone.isConnected) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    await expectLater(connect(), _fails(RemoteRadioError.blocked));

    await pc.stop();
    await radio.close();
  }, timeout: const Timeout(Duration(minutes: 3)));
}
