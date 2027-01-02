import 'dart:convert';

import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/models/channel.dart';
import 'package:meshcore_open/models/channel_message.dart';
import 'package:meshcore_open/review_mode/review_radio.dart';
import 'package:meshcore_open/review_mode/review_script.dart';
import 'package:meshcore_open/services/message_retry_service.dart';
import 'package:meshcore_open/services/path_history_service.dart';
import 'package:meshcore_open/services/remote_radio/remote_links.dart';
import 'package:meshcore_open/services/remote_radio/remote_radio_models.dart';
import 'package:meshcore_open/services/remote_radio/remote_radio_store.dart';
import 'package:meshcore_open/services/storage_service.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:pointycastle/export.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_remote_pc.dart';

Future<void> _waitFor(bool Function() condition, {int seconds = 10}) async {
  final end = DateTime.now().add(Duration(seconds: seconds));
  while (!condition()) {
    if (DateTime.now().isAfter(end)) fail('Timed out waiting for condition');
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

/// A radio behind MeshCore Fjernradio. While [silent], commands pile up as on
/// a radio whose Wi-Fi lets nothing in, and run once it is back.
class _Radio {
  _Radio() {
    _radio.frames.listen((frame) => _reply?.call(frame));
  }

  final ReviewRadio _radio = ReviewRadio(
    scheduledMessageInterval: const Duration(hours: 1),
    ackDelay: const Duration(milliseconds: 50),
    replyDelay: const Duration(hours: 1),
  );
  void Function(Uint8List)? _reply;

  /// Commands the radio has run, in order.
  final List<Uint8List> ran = [];
  final List<Uint8List> waiting = [];
  bool silent = false;
  bool refusesScope = false;

  void onCommand(Uint8List command, void Function(Uint8List) reply) {
    _reply = reply;
    if (silent) {
      waiting.add(command);
    } else {
      _run(command);
    }
  }

  void _run(Uint8List command) {
    ran.add(command);
    if (refusesScope && command[0] == cmdSetFloodScope && command.length > 2) {
      err();
    } else {
      _radio.handle(command);
    }
  }

  /// What MeshCore Fjernradio sends for a command it has given up on.
  void err() => _reply!(Uint8List.fromList([respCodeErr, 1]));

  void wake() {
    silent = false;
    waiting.forEach(_run);
    waiting.clear();
  }

  List<Uint8List> get scopes =>
      ran.where((frame) => frame[0] == cmdSetFloodScope).toList();

  void dispose() => _radio.dispose();
}

/// A repeater's copy of a channel message, as the radio logs it.
Uint8List _heardFromRepeater(Uint8List psk, String text, int timestampSecs) {
  final plain = <int>[
    for (var i = 0; i < 4; i++) (timestampSecs >> (8 * i)) & 0xFF,
    0,
    ...utf8.encode(text),
    0,
  ];
  final padded = Uint8List(((plain.length + 15) ~/ 16) * 16)
    ..setRange(0, plain.length, plain);
  final cipher = ECBBlockCipher(AESEngine())..init(true, KeyParameter(psk));
  final encrypted = Uint8List(padded.length);
  for (var i = 0; i < padded.length; i += 16) {
    cipher.processBlock(padded, i, encrypted, i);
  }
  final key32 = Uint8List(32)..setRange(0, 16, psk);
  final mac = crypto.Hmac(crypto.sha256, key32).convert(encrypted).bytes;
  return Uint8List.fromList([
    pushCodeLogRxData,
    40, // snr
    0xA0, // rssi
    0x15, // flood route, GRP_TXT payload
    1, // one 1-byte hop
    0x42,
    crypto.sha256.convert(psk).bytes[0],
    mac[0],
    mac[1],
    ...encrypted,
  ]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MeshCoreConnector connector;
  late MessageRetryService retry;
  late _Radio radio;
  final reset = buildSetFloodScopeFrame('');

  // One connector for the file: the notification service it starts accepts a
  // single listener per process.
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    connector = MeshCoreConnector();
    retry = MessageRetryService();
    connector.initialize(
      retryService: retry,
      pathHistoryService: PathHistoryService(StorageService()),
    );
  });

  tearDownAll(() {
    connector.dispose();
    retry.dispose();
  });

  setUp(() async {
    radio = _Radio();
    final pc = FakeRemotePc()
      ..radios['a'] = ('HE02-Remote', true)
      ..onCommand = radio.onCommand;
    RemoteLinks.instance = pc.links();
    await RemoteRadioStore().savePc(const RemotePc(id: 'pc', name: 'Home'));
    await connector.connectTcp(host: remoteHostFor('pc', 'a'), port: 1);
    await _waitFor(() => connector.channelMapConfirmed);
    await Future<void>.delayed(const Duration(milliseconds: 500));
  });

  tearDown(() async {
    await connector.disconnect();
    await RemoteLinks.instance.close();
    radio.dispose();
  });

  Channel channel() => connector.channels.firstWhere((c) => c.index == 0);

  ChannelMessage message(String text) => connector
      .getChannelMessages(channel())
      .lastWhere((m) => m.isOutgoing && m.text == text);

  test(
    'the late ERR for an old question does not fail a new message',
    () async {
      radio.silent = true;
      await connector.sendFrame(buildGetStatsFrame(1));
      await Future<void>.delayed(const Duration(milliseconds: 10500));
      expect(connector.isRadioSilent, isFalse);

      final sending = connector.sendChannelMessage(
        channel(),
        'after the question',
        region: 'no-11',
      );
      await _waitFor(() => radio.waiting.any((f) => f[0] == cmdSetFloodScope));
      radio.err();
      await _waitFor(() => connector.isRadioSilent);
      expect(
        message('after the question').status,
        ChannelMessageStatus.pending,
      );

      // Fjernradio has given up on the question, but not on the message.
      radio.waiting.removeWhere((f) => f[0] == cmdGetStats);
      radio.wake();
      await sending;
      expect(message('after the question').status, ChannelMessageStatus.sent);
      expect(connector.isRadioSilent, isFalse);
      expect(radio.scopes, hasLength(2));
      expect(radio.scopes.last, reset);
    },
    timeout: const Timeout(Duration(seconds: 60)),
  );

  test('the region is reset after a send that failed, and a repeater that '
      'repeats the message shows it was sent', () async {
    radio.refusesScope = true;
    await expectLater(
      connector.sendChannelMessage(channel(), 'refused', region: 'no-11'),
      throwsA(anything),
    );
    expect(message('refused').status, ChannelMessageStatus.failed);
    await _waitFor(() => radio.scopes.length == 2);
    expect(radio.scopes.last, reset);
    // An ERR that comes at once is the radio's own.
    expect(connector.isRadioSilent, isFalse);

    connector.handleFrameForTest(
      _heardFromRepeater(
        Channel.parsePskHex(ReviewScript.channels[0].pskHex),
        '${connector.selfName}: refused',
        message('refused').timestamp.millisecondsSinceEpoch ~/ 1000,
      ),
    );
    await _waitFor(
      () => message('refused').status == ChannelMessageStatus.sent,
    );
  });

  test('a reboot is only sent to a radio that answers', () async {
    radio.silent = true;
    await expectLater(
      connector.rebootDevice(),
      throwsA(isA<RadioSilentException>()),
    );
    expect(connector.isRadioSilent, isTrue);
    expect(radio.waiting.any((f) => f[0] == cmdReboot), isFalse);

    radio.wake();
    await _waitFor(() => !connector.isRadioSilent);
    await connector.rebootDevice();
    await _waitFor(
      () => radio.ran.any((f) => listEquals(f, buildRebootFrame())),
    );
  }, timeout: const Timeout(Duration(seconds: 60)));
}
