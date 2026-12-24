// Not part of `flutter test`: needs the internet and iroh's library
// (`dart run iroh_quic:setup`). Run with `flutter test test_net`.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:iroh_flutter/iroh_flutter.dart';
import 'package:meshcore_open/services/remote_radio/remote_links.dart';
import 'package:meshcore_open/services/remote_radio/remote_radio_models.dart';
import 'package:meshcore_open/services/remote_radio/remote_radio_store.dart';
import 'package:meshcore_open/services/tcp_transport_service.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// As MeshCore Fjernradio 0.6.0: any number of streams on one connection.
class _Pc {
  _Pc(this.endpoint);

  final Endpoint endpoint;
  int connections = 0;
  final List<String> inUse = [];

  Future<void> run() async {
    while (true) {
      try {
        final connection = await endpoint.accept();
        if (connection == null) return;
        connections++;
        unawaited(_connection(connection));
      } on IrohException {
        // Late answers from relays end up here; they are no phone.
      }
    }
  }

  Future<void> _connection(Connection connection) async {
    try {
      while (true) {
        final (send, recv) = await connection.acceptBi();
        unawaited(_stream(send, recv));
      }
    } on IrohException {
      // The phone is gone.
    }
  }

  Future<void> _stream(SendStream send, RecvStream recv) async {
    final head = await recv.readExact(2);
    final ask =
        jsonDecode(utf8.decode(await recv.readExact(head[0] << 8 | head[1])))
            as Map;
    final body = utf8.encode(
      jsonEncode({
        'ok': true,
        if (ask['do'] == 'list') ...{
          'name': 'PC',
          'radios': [
            for (final id in ['a', 'b']) {'id': id, 'name': 'Radio $id'},
          ],
        },
      }),
    );
    await send.writeAll([body.length >> 8, body.length & 0xff, ...body]);
    if (ask['do'] != null) return send.finish();
    final radio = ask['radio'] as String;
    inUse.add(radio);
    try {
      while (true) {
        final data = await recv.read(4096);
        if (data == null) break;
        await send.writeAll([0x3e, ...data.skip(1)]);
      }
      await send.reset(1);
    } on IrohException {
      // Cut off.
    }
    inUse.remove(radio);
  }
}

void main() {
  test('change radio on one connection, through the real network', () async {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    await PrefsManager.initialize();
    await Iroh.init();
    final endpoint = await Endpoint.bind(
      secretKey: SecretKey.fromBytes(randomBytes(32)),
      alpns: ['la8dka/fjernradio/1'.codeUnits],
    );
    while (endpoint.addr.relayUrls.isEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    final pc = _Pc(endpoint);
    unawaited(pc.run());
    final id = endpoint.addr.id.toZ32();
    final paired = RemotePc(
      id: id,
      name: 'PC',
      relayUrl: endpoint.addr.relayUrls.first.value,
    );
    await RemoteRadioStore().savePc(paired);
    final clock = Stopwatch()..start();
    void result(String what) {
      stdout.writeln('RESULT $what in ${clock.elapsedMilliseconds} ms');
      clock.reset();
    }

    expect((await RemoteLinks.instance.refresh(paired)).radios, hasLength(2));
    result('first list');
    final phone = TcpTransportService();
    for (final radio in ['a', 'b', 'a', 'b']) {
      clock.reset();
      await RemoteLinks.instance.check(paired, radio);
      await phone.connect(host: remoteHostFor(id, radio), port: 1);
      result('radio $radio');
      expect(phone.activeEndpoint, 'Radio $radio');
      for (var i = 0; i < 20; i++) {
        final next = phone.frameStream.first;
        final payload = Uint8List.fromList(List.filled(150, i));
        await phone.write(payload);
        expect(await next, payload);
      }
      // The list while a radio is in use.
      await RemoteLinks.instance.refresh(paired);
      expect(phone.isConnected, isTrue);
      await phone.disconnect();
    }
    for (var i = 0; i < 50 && pc.inUse.isNotEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    expect(pc.inUse, isEmpty);
    expect(pc.connections, 1);

    // All channels in about one round trip.
    await phone.connect(host: remoteHostFor(id, 'a'), port: 1);
    final got = <int>[];
    final all = phone.frameStream.take(41).forEach((f) {
      if (f.first == 18) got.add(f[1]);
    });
    // The fake radio sends back what it is sent, so these look like answers.
    await phone.write(Uint8List.fromList([13, 9, 175, 40]));
    await Future<void>.delayed(const Duration(milliseconds: 500));
    for (var i = 0; i < 40; i++) {
      await phone.write(Uint8List.fromList([18, i]));
    }
    await all;
    expect(got, List.generate(40, (i) => i));
    await phone.disconnect();

    // The connection dies unseen by the app, which gets a new one by itself.
    await RemoteLinks.instance.close();
    clock.reset();
    await phone.connect(host: remoteHostFor(id, 'a'), port: 1);
    result('after a lost connection');
    expect(pc.connections, 2);
    await phone.disconnect();
    await RemoteLinks.instance.close();
    await endpoint.close();
  }, timeout: const Timeout(Duration(minutes: 3)));
}
