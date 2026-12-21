import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/models/contact.dart';
import 'package:meshcore_open/models/message.dart';
import 'package:meshcore_open/services/message_retry_service.dart';

/// Firmware such as Wadamesh replaces the app's timestamp with its own, so
/// RESP_CODE_SENT and the ACK carry a hash the app cannot precompute.
Contact _contact([int seed = 0xAA]) => Contact(
  publicKey: Uint8List.fromList(List<int>.generate(32, (i) => seed + i)),
  name: 'T-Deck $seed',
  type: 1,
  pathLength: 3,
  path: Uint8List.fromList(const [0x11, 0x22, 0x33]),
  lastSeen: DateTime.now(),
);

void main() {
  late MessageRetryService service;
  late Map<String, Message> latest;
  late List<int> sends;
  final selfKey = Uint8List(32);
  const firmwareHash = 0x1234ABCD;

  setUp(() {
    service = MessageRetryService(
      sentWatchdogGrace: const Duration(milliseconds: 10),
    );
    latest = {};
    sends = [];
    service.initialize(
      RetryServiceConfig(
        sendMessage: (_, _, attempt, _) async => sends.add(attempt),
        addMessage: (_, m) => latest[m.messageId] = m,
        updateMessage: (m) => latest[m.messageId] = m,
        getSelfPublicKey: () => selfKey,
        calculateTimeout: (_, _, {String? contactKey, int? deviceTimeoutMs}) =>
            300,
      ),
    );
  });

  tearDown(() => service.dispose());

  test('SENT with a firmware hash is matched to the waiting send', () async {
    await service.sendMessageWithRetry(contact: _contact(), text: 'hello');
    await pumpEventQueue();

    expect(service.updateMessageFromSent(firmwareHash, 0), isTrue);
    expect(latest.values.single.status, MessageStatus.sent);
    expect(latest.values.single.expectedAckHash, firmwareHash);
  });

  test('the ACK with the firmware hash delivers and stops retries', () async {
    await service.sendMessageWithRetry(contact: _contact(), text: 'hello');
    await pumpEventQueue();
    service.updateMessageFromSent(firmwareHash, 0);

    service.handleAckReceived(firmwareHash, 900);

    expect(latest.values.single.status, MessageStatus.delivered);
    expect(service.hasPendingMessages, isFalse);
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    expect(sends, [0]);
  });

  test('an unmatched SENT with nothing waiting is not claimed', () async {
    expect(service.updateMessageFromSent(firmwareHash, 0), isFalse);
  });

  test('a SENT is not claimed twice', () async {
    await service.sendMessageWithRetry(contact: _contact(), text: 'hello');
    await pumpEventQueue();

    expect(service.updateMessageFromSent(firmwareHash, 0), isTrue);
    expect(service.updateMessageFromSent(0x0BADF00D, 0), isFalse);
  });

  test(
    'after an order-matched SENT, the precomputed hash still delivers',
    () async {
      await service.sendMessageWithRetry(contact: _contact(), text: 'hello');
      await pumpEventQueue();
      service.updateMessageFromSent(firmwareHash, 0);

      final timestamp =
          latest.values.single.timestamp.millisecondsSinceEpoch ~/ 1000;
      service.handleAckReceived(
        MessageRetryService.computeExpectedAckHash(
          timestamp,
          0,
          'hello',
          selfKey,
        ),
        500,
      );

      expect(latest.values.single.status, MessageStatus.delivered);
    },
  );

  int precomputed(Message m, String text) =>
      MessageRetryService.computeExpectedAckHash(
        m.timestamp.millisecondsSinceEpoch ~/ 1000,
        0,
        text,
        selfKey,
      );

  test('standard firmware: SENT and ACK carry the precomputed hash', () async {
    await service.sendMessageWithRetry(contact: _contact(), text: 'hello');
    await pumpEventQueue();
    final hash = precomputed(latest.values.single, 'hello');

    expect(
      service.updateMessageFromSent(hash, 0, commandCode: cmdSendTxtMsg),
      isTrue,
    );
    expect(latest.values.single.expectedAckHash, hash);
    service.handleAckReceived(hash, 500);
    expect(latest.values.single.status, MessageStatus.delivered);
  });

  test('two messages out at once are credited in send order', () async {
    await service.sendMessageWithRetry(contact: _contact(0x10), text: 'first');
    await service.sendMessageWithRetry(contact: _contact(0x40), text: 'second');
    await pumpEventQueue();
    Message byText(String t) => latest.values.firstWhere((m) => m.text == t);

    expect(
      service.updateMessageFromSent(0x1111, 0, commandCode: cmdSendTxtMsg),
      isTrue,
    );
    expect(
      service.updateMessageFromSent(0x2222, 0, commandCode: cmdSendTxtMsg),
      isTrue,
    );
    expect(byText('first').expectedAckHash, 0x1111);
    expect(byText('second').expectedAckHash, 0x2222);

    service.handleAckReceived(0x2222, 500);
    service.handleAckReceived(0x1111, 500);
    expect(byText('first').status, MessageStatus.delivered);
    expect(byText('second').status, MessageStatus.delivered);
  });

  test('a status request\'s SENT is never credited to a message', () async {
    await service.sendMessageWithRetry(contact: _contact(), text: 'hello');
    await pumpEventQueue();

    expect(
      service.updateMessageFromSent(0x3333, 0, commandCode: cmdSendStatusReq),
      isFalse,
    );
    expect(latest.values.single.status, MessageStatus.pending);
    // The message's own SENT is still taken afterwards.
    expect(
      service.updateMessageFromSent(
        firmwareHash,
        0,
        commandCode: cmdSendTxtMsg,
      ),
      isTrue,
    );
  });

  test('a SENT goes to the send its frame names, not the oldest', () async {
    await service.sendMessageWithRetry(contact: _contact(0x10), text: 'kari');
    await service.sendMessageWithRetry(contact: _contact(0x40), text: 'per');
    await pumpEventQueue();
    Message byText(String t) => latest.values.firstWhere((m) => m.text == t);
    SentTextKey keyOf(int seed, Message m) => (
      prefixHex: pubKeyToHex(_contact(seed).publicKey.sublist(0, 6)),
      timestamp: m.timestamp.millisecondsSinceEpoch ~/ 1000,
      attempt: 0,
    );

    // Per's frame reached the radio first.
    expect(
      service.updateMessageFromSent(
        0x2222,
        0,
        commandCode: cmdSendTxtMsg,
        textKey: keyOf(0x40, byText('per')),
      ),
      isTrue,
    );
    expect(
      service.updateMessageFromSent(
        0x1111,
        0,
        commandCode: cmdSendTxtMsg,
        textKey: keyOf(0x10, byText('kari')),
      ),
      isTrue,
    );
    expect(byText('per').expectedAckHash, 0x2222);
    expect(byText('kari').expectedAckHash, 0x1111);

    service.handleAckReceived(0x2222, 500);
    expect(byText('per').status, MessageStatus.delivered);
    expect(byText('kari').status, isNot(MessageStatus.delivered));
  });
}
