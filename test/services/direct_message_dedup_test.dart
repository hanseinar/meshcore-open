import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/models/message.dart';
import 'package:meshcore_open/services/direct_message_dedup.dart';

final _eivind = Uint8List.fromList(List.filled(32, 0xE1));
final _kari = Uint8List.fromList(List.filled(32, 0xA2));

DateTime _t(int minute, [int second = 0]) =>
    DateTime(2026, 12, 5, 12, minute, second);

Message _in(
  String text,
  DateTime sent, {
  DateTime? received,
  Uint8List? from,
}) => Message(
  senderKey: from ?? _eivind,
  text: text,
  timestamp: sent,
  receivedAt: received ?? sent,
  isOutgoing: false,
);

Message _out(String text, DateTime at) =>
    Message(senderKey: _eivind, text: text, timestamp: at, isOutgoing: true);

/// Feeds copies through the dedup like the connector does and returns what
/// ends up in the conversation.
List<Message> _feed(DirectMessageDedup dedup, List<Message> copies) {
  final history = <Message>[];
  for (final m in copies) {
    if (m.isOutgoing) {
      history.add(m);
      continue;
    }
    if (!dedup.isRepeat(m, history, now: m.receivedAt)) history.add(m);
  }
  return history;
}

void main() {
  const text = 'Ja det har i hvert fall fungert mot andre';

  test('retries with a new timestamp each attempt are shown once', () {
    final shown = _feed(DirectMessageDedup(), [
      _in(text, _t(33, 5)),
      _in(text, _t(33, 40)),
      _in(text, _t(34, 15)),
      _in(text, _t(34, 50)),
    ]);
    expect(shown, hasLength(1));
  });

  test('a copy arriving after a reply is still recognised', () {
    final shown = _feed(DirectMessageDedup(), [
      _in('En test', _t(15, 0)),
      _in('En test', _t(15, 30)),
      _out('Hmm. Den kommer flere ganger', _t(16, 10)),
      _in('En test', _t(16, 40)),
    ]);
    expect(shown.where((m) => !m.isOutgoing), hasLength(1));
    expect(shown, hasLength(2));
  });

  test('the window slides along a long run of retries', () {
    final shown = _feed(DirectMessageDedup(), [
      for (var i = 0; i < 6; i++) _in(text, _t(20 + i * 2)),
    ]);
    expect(shown, hasLength(1));
  });

  test('same sender timestamp and text is a repeat however late', () {
    final dedup = DirectMessageDedup();
    final first = _in(text, _t(10));
    final history = [first];
    final late = _in(text, _t(10), received: _t(50));
    expect(dedup.isRepeat(late, history, now: _t(50)), isTrue);
  });

  test('the same text sent again after the window is shown', () {
    final shown = _feed(DirectMessageDedup(), [
      _in('ok', _t(10)),
      _in('ok', _t(20)),
    ]);
    expect(shown, hasLength(2));
  });

  test('old queued messages are not merged by a burst of delivery', () {
    // Delivered together from the radio queue, but sent an hour apart.
    final shown = _feed(DirectMessageDedup(), [
      _in('ok', DateTime(2026, 12, 5, 9), received: _t(30, 0)),
      _in('ok', DateTime(2026, 12, 5, 10), received: _t(30, 1)),
    ]);
    expect(shown, hasLength(2));
  });

  test('different text or different sender is never a repeat', () {
    final shown = _feed(DirectMessageDedup(), [
      _in(text, _t(33)),
      _in('Noe annet', _t(33, 20)),
      _in(text, _t(33, 30), from: _kari),
    ]);
    expect(shown, hasLength(3));
  });

  test('outgoing messages are never dropped', () {
    final dedup = DirectMessageDedup();
    expect(dedup.isRepeat(_out(text, _t(1)), [_out(text, _t(1))]), isFalse);
  });
}
