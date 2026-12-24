import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/services/remote_radio/remote_links.dart';
import 'package:meshcore_open/services/remote_radio/remote_radio_models.dart';
import 'package:meshcore_open/services/remote_radio/remote_radio_store.dart';
import 'package:meshcore_open/services/tcp_transport_service.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_remote_pc.dart';

const _pc = RemotePc(id: 'pc', name: 'Paired');

Matcher _fails(RemoteRadioError error) =>
    throwsA(isA<RemoteRadioException>().having((e) => e.error, 'error', error));

void main() {
  final store = RemoteRadioStore();
  late FakeRemotePc pc;
  late RemoteLinks links;

  void use(FakeRemotePc fake) {
    pc = fake;
    links = RemoteLinks.instance = pc.links();
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    await store.savePc(_pc);
    use(FakeRemotePc()..radios.addAll({'a': ('T1000-E', true)}));
  });

  tearDown(() async {
    await links.close();
    RemoteLinks.instance = RemoteLinks();
  });

  test('the first question uses up the code and fills the list', () async {
    RemoteRadioStore.pendingTokens['pc'] = 'token';
    await links.refresh(_pc);
    expect(pc.asked.single['token'], 'token');
    expect(RemoteRadioStore.pendingTokens, isEmpty);
    expect(store.pc('pc')!.name, 'ham-991a');
    expect(store.pc('pc')!.radios!.single.name, 'T1000-E');
    expect(store.nameOf(remoteHostFor('pc', 'a')), 'T1000-E');
  });

  test('finds, adds, renames and removes a radio', () async {
    pc.found.add({'kind': 'bluetooth', 'address': 'C1', 'name': 'HE02'});
    final found = (await links.find(_pc)).single;
    await expectLater(
      links.add(_pc, found, pin: '000000'),
      _fails(RemoteRadioError.pin),
    );
    final id = await links.add(_pc, found, pin: '123456');
    expect(store.pc('pc')!.radios!.map((r) => r.id), ['a', id]);
    await links.rename(_pc, id, 'Hytta');
    expect(store.nameOf(remoteHostFor('pc', id)), 'Hytta');
    await links.remove(_pc, id);
    expect(store.pc('pc')!.radios!.single.id, 'a');
    await expectLater(links.check(_pc, id), _fails(RemoteRadioError.gone));
    expect(pc.dials, 1);
  });

  test('radio data goes through, and changing radio keeps the connection, '
      'without waiting for the network', () async {
    pc.radios['b'] = ('HE02', true);
    final transport = TcpTransportService();
    Future<void> connect(String id) =>
        transport.connect(host: remoteHostFor('pc', id), port: 1);

    await connect('a');
    expect(transport.activeEndpoint, 'T1000-E');
    final frame = transport.frameStream.first;
    await transport.write(Uint8List.fromList([7, 8, 9]));
    expect(await frame, [7, 8, 9]);
    // Asking about another radio leaves the one in use alone.
    await links.check(_pc, 'b');
    expect(pc.inUse, ['a']);

    await transport.disconnect();
    await connect('b');
    expect(pc.inUse, ['b']);
    expect(pc.dials, 1);
    await transport.disconnect();
    expect(pc.inUse, isEmpty);
  });

  test('a dead connection is replaced', () async {
    await links.refresh(_pc);
    // Asked again at once it is trusted; after a while it must answer.
    await Future<void>.delayed(const Duration(milliseconds: 3100));
    pc.connections.single.dead = true;
    await links.refresh(_pc);
    expect(pc.dials, 2);
    expect(pc.endpointsClosed, 1);
    pc.connections.last.isClosed = true;
    await links.refresh(_pc);
    expect(pc.dials, 3);
  });

  test(
    'the phone moves to another network: found out within seconds',
    () async {
      final transport = TcpTransportService();
      await transport.connect(host: remoteHostFor('pc', 'a'), port: 1);
      await Future<void>.delayed(const Duration(milliseconds: 3200));
      // The connection came along: nothing happens.
      pc.network = '4g';
      await Future<void>.delayed(const Duration(milliseconds: 3200));
      expect(transport.isConnected, isTrue);
      // It did not.
      final lost = expectLater(transport.frameStream, emitsError(anything));
      pc
        ..network = 'wifi'
        ..connections.single.dead = true;
      await lost.timeout(const Duration(seconds: 17));
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(transport.isConnected, isFalse);
      await transport.connect(host: remoteHostFor('pc', 'a'), port: 1);
      expect(pc.dials, 2);
      await transport.disconnect();
    },
  );

  test(
    'a short break on the same network does not cut the radio off',
    () async {
      final transport = TcpTransportService();
      await transport.connect(host: remoteHostFor('pc', 'a'), port: 1);
      pc.connections.single.dead = true;
      await Future<void>.delayed(const Duration(seconds: 26));
      pc.connections.single.dead = false;
      final frame = transport.frameStream.first;
      await transport.write(Uint8List.fromList([5]));
      expect(await frame, [5]);
      expect(pc.dials, 1);
      await transport.disconnect();
    },
    timeout: const Timeout(Duration(seconds: 60)),
  );

  test('tells why the radio in use is out of reach', () async {
    final transport = TcpTransportService();
    Future<void> connect() =>
        transport.connect(host: remoteHostFor('pc', 'a'), port: 1);
    pc.reachable = false;
    await expectLater(connect(), _fails(RemoteRadioError.unreachable));
    expect(links.problem.value, RemoteRadioError.unreachable);
    pc
      ..reachable = true
      ..radios['a'] = ('T1000-E', false);
    await expectLater(connect(), _fails(RemoteRadioError.radio));
    expect(links.problem.value, RemoteRadioError.radio);
    pc.radios['a'] = ('T1000-E', true);
    await connect();
    expect(links.problem.value, isNull);
    await transport.disconnect();
  });

  test('a PC with the older program still works', () async {
    use(FakeRemotePc(old: true));
    final transport = TcpTransportService();
    await transport.connect(host: remoteHostFor('pc'), port: 1);
    expect(transport.activeEndpoint, 'Paired');
    final frame = transport.frameStream.first;
    await transport.write(Uint8List.fromList([5]));
    expect(await frame, [5]);
    // Looking at the list must not cut it off.
    expect((await links.refresh(_pc)).radios, isNull);
    expect(pc.inUse, [null]);
    await expectLater(links.find(_pc), _fails(RemoteRadioError.bad));
    expect(pc.inUse, [null]);
    await transport.disconnect();
  });
}
