import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/models/contact.dart';
import 'package:meshcore_open/models/message.dart';
import 'package:meshcore_open/services/message_retry_service.dart';

/// Firmware such as Wadamesh replaces the app's timestamp with its own, so
/// RESP_CODE_SENT and the ACK carry a hash the app cannot precompute.
Contact _contact() => Contact(
  publicKey: Uint8List.fromList(List<int>.generate(32, (i) => 0xAA + i)),
  name: 'T-Deck',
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

  test('the precomputed hash still delivers on standard firmware', () async {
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
  });
}
