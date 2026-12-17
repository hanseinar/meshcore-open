import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/helpers/multipart_outcome.dart';
import 'package:meshcore_open/models/message.dart';
import 'package:meshcore_open/services/multipart_send_service.dart';

void main() {
  final service = MultipartSendService.instance;
  var key = 0;
  String nextKey() => 'test:${key++}';

  test('each part waits the full gap after the previous one is done', () async {
    var now = DateTime(2026, 12, 16, 22);
    var waited = Duration.zero;
    final startedAt = <DateTime>[];
    final doneAt = <DateTime>[];
    final sent = <String>[];
    final result = await service.run(
      conversationKey: nextKey(),
      parts: ['(1/3) a..', '(2/3) b..', '(3/3) c'],
      chunks: ['a', 'b', 'c'],
      clock: () => now,
      delay: (d) async {
        expect(d, lessThanOrEqualTo(const Duration(seconds: 1)));
        waited += d;
        now = now.add(d);
      },
      sendPart: (part, _) async {
        sent.add(part);
        startedAt.add(now);
        now = now.add(const Duration(seconds: 5)); // radio takes 5 s
        doneAt.add(now);
        return PartOutcome.sent;
      },
    );
    expect(sent, ['(1/3) a..', '(2/3) b..', '(3/3) c']);
    for (var i = 1; i < sent.length; i++) {
      expect(
        startedAt[i].difference(doneAt[i - 1]),
        greaterThanOrEqualTo(MultipartSendService.minGap),
      );
    }
    expect(waited, MultipartSendService.minGap * 2);
    expect(result.state, MultipartState.done);
  });

  test('the banner gets the time left while waiting', () async {
    var now = DateTime(2026, 12, 16, 22);
    final k = nextKey();
    final left = <Duration>[];
    final notifier = service.progressFor(k);
    void listener() {
      final p = notifier.value;
      if (p?.state == MultipartState.waiting) left.add(p!.waitLeft!);
    }

    notifier.addListener(listener);
    await service.run(
      conversationKey: k,
      parts: ['(1/2) a..', '(2/2) b'],
      chunks: ['a', 'b'],
      gap: const Duration(seconds: 3),
      clock: () => now,
      delay: (d) async => now = now.add(d),
      sendPart: (_, _) async => PartOutcome.sent,
    );
    notifier.removeListener(listener);
    expect(left, [
      const Duration(seconds: 3),
      const Duration(seconds: 2),
      const Duration(seconds: 1),
    ]);
  });

  test('a failed part stops the run and gives back the rest', () async {
    final k = nextKey();
    final sent = <int>[];
    final result = await service.run(
      conversationKey: k,
      parts: ['(1/3) a..', '(2/3) b..', '(3/3) c'],
      chunks: ['a', 'b', 'c'],
      gap: Duration.zero,
      delay: (_) async {},
      sendPart: (_, index) async {
        sent.add(index);
        return index == 1 ? PartOutcome.failed : PartOutcome.delivered;
      },
    );
    expect(sent, [0, 1]);
    expect(result.state, MultipartState.failed);
    expect(result.current, 2);
    expect(result.remainingText, 'b c');
    expect(service.isActive(k), isFalse);
  });

  test('an exception counts as a failed part', () async {
    final result = await service.run(
      conversationKey: nextKey(),
      parts: ['(1/2) a..', '(2/2) b'],
      chunks: ['a', 'b'],
      gap: Duration.zero,
      delay: (_) async {},
      sendPart: (_, _) async => throw StateError('radio gone'),
    );
    expect(result.state, MultipartState.failed);
    expect(result.remainingText, 'a b');
  });

  test('cancel stops before the next part', () async {
    final k = nextKey();
    final sent = <int>[];
    final result = await service.run(
      conversationKey: k,
      parts: ['(1/3) a..', '(2/3) b..', '(3/3) c'],
      chunks: ['a', 'b', 'c'],
      gap: Duration.zero,
      delay: (_) async {},
      sendPart: (_, index) async {
        sent.add(index);
        if (index == 0) service.cancel(k);
        return PartOutcome.sent;
      },
    );
    expect(sent, [0]);
    expect(result.state, MultipartState.cancelled);
    expect(result.remainingText, 'b c');
  });

  test('progress is visible while sending and can be dismissed', () async {
    final k = nextKey();
    final states = <MultipartState?>[];
    final notifier = service.progressFor(k);
    void listener() => states.add(notifier.value?.state);
    notifier.addListener(listener);
    await service.run(
      conversationKey: k,
      parts: ['(1/2) a..', '(2/2) b'],
      chunks: ['a', 'b'],
      gap: Duration.zero,
      delay: (_) async {},
      clock: () => DateTime(2026),
      sendPart: (_, _) async {
        expect(service.isActive(k), isTrue);
        return PartOutcome.sent;
      },
    );
    notifier.removeListener(listener);
    expect(states, contains(MultipartState.sending));
    expect(states.last, MultipartState.done);
    service.dismiss(k);
    expect(notifier.value, isNull);
  });

  group('sendDirectPartAndWait', () {
    final key = Uint8List(32);
    Message out(String text, MessageStatus status, String id) => Message(
      senderKey: key,
      text: text,
      timestamp: DateTime(2026),
      isOutgoing: true,
      status: status,
      messageId: id,
    );

    test('waits until the new message is delivered', () async {
      final list = <Message>[out('old', MessageStatus.delivered, 'old')];
      final changes = ChangeNotifier();
      final future = sendDirectPartAndWait(
        messages: () => list,
        send: () async =>
            list.add(out('(1/2) a..', MessageStatus.pending, 'p')),
        changes: changes,
      );
      await pumpEventQueue();
      list[1] = out('(1/2) a..', MessageStatus.sent, 'p');
      changes.notifyListeners();
      await pumpEventQueue();
      list[1] = out('(1/2) a..', MessageStatus.delivered, 'p');
      changes.notifyListeners();
      expect(await future, PartOutcome.delivered);
    });

    test('a failed message is a failed part', () async {
      final list = <Message>[];
      final changes = ChangeNotifier();
      final future = sendDirectPartAndWait(
        messages: () => list,
        send: () async => list.add(out('x', MessageStatus.pending, 'p')),
        changes: changes,
      );
      await pumpEventQueue();
      list[0] = out('x', MessageStatus.failed, 'p');
      changes.notifyListeners();
      expect(await future, PartOutcome.failed);
    });

    test('no outcome within the timeout is a failed part', () async {
      final list = <Message>[];
      final result = await sendDirectPartAndWait(
        messages: () => list,
        send: () async => list.add(out('x', MessageStatus.pending, 'p')),
        changes: ChangeNotifier(),
        timeout: const Duration(milliseconds: 20),
      );
      expect(result, PartOutcome.failed);
    });
  });

  test('a run uses the gap it is given', () async {
    var now = DateTime(2026, 12, 17);
    var waited = Duration.zero;
    await service.run(
      conversationKey: nextKey(),
      parts: ['(1/2) a..', '(2/2) b'],
      chunks: ['a', 'b'],
      gap: const Duration(seconds: 45),
      clock: () => now,
      delay: (d) async {
        waited += d;
        now = now.add(d);
      },
      sendPart: (_, _) async => PartOutcome.sent,
    );
    expect(waited, const Duration(seconds: 45));
  });
}
