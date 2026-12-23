import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/services/remote_radio/remote_pipe.dart';
import 'package:meshcore_open/services/remote_radio/remote_radio_models.dart';
import 'package:meshcore_open/services/remote_radio/remote_share_service.dart';
import 'package:meshcore_open/services/remote_radio/shared_radio_port.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Two connected ends in memory.
class _Pipe implements RemotePipe {
  _Pipe._(this.peerId);

  static (_Pipe phone, _Pipe pc) pair(String phoneId) {
    final phone = _Pipe._('pc-pc-pc-pc');
    final pc = _Pipe._(phoneId);
    phone._other = pc;
    pc._other = phone;
    return (phone, pc);
  }

  late final _Pipe _other;
  final List<int> _buffer = [];
  Completer<void> _news = Completer<void>();
  bool closed = false;

  @override
  final String peerId;

  @override
  RemoteRoute? get route => null;

  void _wake() {
    if (!_news.isCompleted) _news.complete();
  }

  @override
  Future<Uint8List?> read() async {
    while (_buffer.isEmpty) {
      if (closed) return null;
      await _news.future;
      _news = Completer<void>();
    }
    final data = Uint8List.fromList(_buffer);
    _buffer.clear();
    return data;
  }

  @override
  Future<Uint8List> readExact(int length) async {
    while (_buffer.length < length) {
      if (closed) throw StateError('closed');
      await _news.future;
      _news = Completer<void>();
    }
    final data = Uint8List.fromList(_buffer.sublist(0, length));
    _buffer.removeRange(0, length);
    return data;
  }

  @override
  Future<void> write(Uint8List data) async {
    if (closed) throw StateError('closed');
    _other._buffer.addAll(data);
    _other._wake();
  }

  @override
  Future<void> close() async {
    closed = _other.closed = true;
    _wake();
    _other._wake();
  }

  @override
  Future<void> closeAfterWrite() => close();
}

class _Radio implements SharedRadioPort {
  final StreamController<Uint8List> out = StreamController<Uint8List>();
  final List<int> written = [];
  bool closed = false;

  @override
  Stream<Uint8List> get bytes => out.stream;

  @override
  Future<void> write(Uint8List data) async => written.addAll(data);

  @override
  Future<void> close() async => closed = true;
}

Uint8List _bytes(List<int> data) => Uint8List.fromList(data);

Matcher _refused(RemoteRadioError error) =>
    throwsA(isA<RemoteRadioException>().having((e) => e.error, 'error', error));

void main() {
  late RemoteShareService service;
  late List<_Radio> radios;
  Object? openError;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    radios = [];
    openError = null;
    service = RemoteShareService(
      openRadio: (_) async {
        if (openError != null) throw openError!;
        radios.add(_Radio());
        return radios.last;
      },
    );
    // Without iroh's library this only turns sharing on, which is enough.
    await service.start(const SharedRadio.tcp('127.0.0.1', 5000));
  });

  tearDown(() => service.stop());

  String token() => service.access.newToken(DateTime.now());

  test('tells what happened, newest first', () async {
    Future<void> refusedPhone() async {
      final (phone, pc) = _Pipe.pair('stranger-id');
      unawaited(service.serve(pc));
      await expectLater(
        askForRadio(phone, null),
        _refused(RemoteRadioError.notApproved),
      );
    }

    await refusedPhone();
    await refusedPhone();
    final (phone, pc) = _Pipe.pair('phone-one-id');
    final served = service.serve(pc);
    await askForRadio(phone, token());
    await pumpEventQueue();
    expect(service.activeSince, isNotNull);
    expect(service.radioLastHeard, isNull);
    radios.single.out.add(_bytes([0x3e, 1, 0, 5]));
    await pumpEventQueue();
    expect(service.radioLastHeard, isNotNull);
    await radios.single.out.close();
    await served;
    expect(service.events.map((e) => (e.type, e.phone)), [
      (ShareEventType.radioLost, 'Phone 1'),
      (ShareEventType.phoneConnected, 'Phone 1'),
      (ShareEventType.phoneRefused, null),
    ]);

    openError = StateError('no radio');
    final (again, pcAgain) = _Pipe.pair('phone-one-id');
    unawaited(service.serve(pcAgain));
    await expectLater(
      askForRadio(again, null),
      _refused(RemoteRadioError.radio),
    );
    expect(service.events.first.type, ShareEventType.radioFailed);
  });

  test('passes bytes both ways and closes the radio afterwards', () async {
    final (phone, pc) = _Pipe.pair('phone-one-id');
    final served = service.serve(pc);
    await askForRadio(phone, token());
    expect(service.activePhoneId, 'phone-one-id');

    await phone.write(_bytes([0x3c, 1, 0, 22]));
    radios.single.out.add(_bytes([0x3e, 1, 0, 5]));
    radios.single.out.add(_bytes([0x3e, 1, 0, 6]));
    expect(await phone.readExact(8), [0x3e, 1, 0, 5, 0x3e, 1, 0, 6]);
    expect(radios.single.written, [0x3c, 1, 0, 22]);

    await phone.close();
    await served;
    expect(radios.single.closed, isTrue);
    expect(service.activePhoneId, isNull);
  });

  test('an unknown phone never opens the radio', () async {
    final (phone, pc) = _Pipe.pair('phone-one-id');
    unawaited(service.serve(pc));
    await expectLater(
      askForRadio(phone, 'wrong'),
      _refused(RemoteRadioError.notApproved),
    );
    expect(radios, isEmpty);
  });

  test('a second phone has to wait', () async {
    final (first, firstPc) = _Pipe.pair('phone-one-id');
    unawaited(service.serve(firstPc));
    await askForRadio(first, token());
    final (second, secondPc) = _Pipe.pair('phone-two-id');
    unawaited(service.serve(secondPc));
    await expectLater(
      askForRadio(second, token()),
      _refused(RemoteRadioError.busy),
    );
    expect(service.activePhoneId, 'phone-one-id');
    expect(first.closed, isFalse);
  });

  test('the same phone replaces its old connection', () async {
    final (old, oldPc) = _Pipe.pair('phone-one-id');
    unawaited(service.serve(oldPc));
    await askForRadio(old, token());
    final (fresh, freshPc) = _Pipe.pair('phone-one-id');
    unawaited(service.serve(freshPc));
    await askForRadio(fresh, null);
    expect(old.closed, isTrue);
    expect(radios.first.closed, isTrue);
    expect(radios.last.closed, isFalse);
    expect(service.activePhoneId, 'phone-one-id');
  });

  test('blocking throws the phone out and keeps it out', () async {
    final (phone, pc) = _Pipe.pair('phone-one-id');
    final served = service.serve(pc);
    await askForRadio(phone, token());
    await service.setBlocked(service.phones.single, true);
    await served;
    expect(phone.closed, isTrue);
    expect(radios.single.closed, isTrue);

    final (again, againPc) = _Pipe.pair('phone-one-id');
    unawaited(service.serve(againPc));
    await expectLater(
      askForRadio(again, null),
      _refused(RemoteRadioError.blocked),
    );
    expect(RemoteShareService().phones.single.blocked, isTrue);
  });

  test('a radio that does not open is reported to both sides', () async {
    openError = StateError('port busy');
    final (phone, pc) = _Pipe.pair('phone-one-id');
    unawaited(service.serve(pc));
    await expectLater(
      askForRadio(phone, token()),
      _refused(RemoteRadioError.radio),
    );
    expect(service.radioFailed, isTrue);
  });

  test('the phone is cut off when the radio disappears', () async {
    final (phone, pc) = _Pipe.pair('phone-one-id');
    final served = service.serve(pc);
    await askForRadio(phone, token());
    await radios.single.out.close();
    await served;
    expect(phone.closed, isTrue);
  });
}
