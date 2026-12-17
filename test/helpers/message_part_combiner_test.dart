import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/helpers/message_part_combiner.dart';

class _M {
  const _M(this.sender, this.text, this.sentAt, {this.translated});
  final String sender;
  final String text;
  final DateTime sentAt;
  final String? translated;
}

DateTime _t(int minute, [int second = 0]) =>
    DateTime(2026, 12, 17, 16, minute, second);

List<_M> _combine(List<_M> messages) => MessagePartCombiner.combine<_M>(
  messages,
  textOf: (m) => m.text,
  translatedTextOf: (m) => m.translated,
  senderOf: (m) => m.sender,
  sentAtOf: (m) => m.sentAt,
  withText: (anchor, text, translated) =>
      _M(anchor.sender, text, anchor.sentAt, translated: translated),
  missingText: (n, total) => '[part $n of $total missing]',
  isOwn: (m) => m.sender == 'me',
);

void main() {
  group('MessagePart.parse', () {
    test('reads number, total and body without the continuation mark', () {
      final part = MessagePart.parse('(1/3) Hei der..')!;
      expect(part.number, 1);
      expect(part.total, 3);
      expect(part.body, 'Hei der');
    });

    test('the last part keeps its own trailing dots', () {
      expect(MessagePart.parse('(3/3) Slutt..')!.body, 'Slutt..');
    });

    test('ordinary text and impossible numbers are not parts', () {
      expect(MessagePart.parse('Hei (1/3) der'), isNull);
      expect(MessagePart.parse('(1/1) alene'), isNull);
      expect(MessagePart.parse('(4/3) for stor'), isNull);
      expect(MessagePart.parse('(0/3) null'), isNull);
    });
  });

  test('parts that arrived out of order are shown as one, in order', () {
    final out = _combine([
      _M('Geir', 'Hei', _t(30)),
      _M('Hans', '(1/4) En..', _t(31, 0)),
      _M('Hans', '(4/4) fire.', _t(31, 30)),
      _M('Hans', '(3/4) tre..', _t(31, 20)),
      _M('Hans', '(2/4) to..', _t(31, 10)),
      _M('Geir', 'Etter', _t(33)),
    ]);
    expect(out.map((m) => m.text), ['Hei', 'En to tre fire.', 'Etter']);
  });

  test('a missing part is marked and the rest are combined', () {
    final out = _combine([
      _M('Tor', '(1/4) En..', _t(31)),
      _M('Tor', '(4/4) fire.', _t(32)),
      _M('Tor', '(3/4) tre..', _t(32, 30)),
    ]);
    expect(out.single.text, 'En [part 2 of 4 missing] tre fire.');
  });

  test('the combined message sits where the last part arrived', () {
    final out = _combine([
      _M('Hans', '(1/2) En..', _t(31)),
      _M('Geir', 'Mellom', _t(31, 5)),
      _M('Hans', '(2/2) to.', _t(31, 20)),
    ]);
    expect(out.map((m) => m.text), ['Mellom', 'En to.']);
  });

  test('a single part is left as it is', () {
    final out = _combine([_M('Hans', '(2/3) bare denne..', _t(31))]);
    expect(out.single.text, '(2/3) bare denne..');
  });

  test('different senders are never combined', () {
    final out = _combine([
      _M('Hans', '(1/2) Hans en..', _t(31)),
      _M('Geir', '(2/2) Geir to.', _t(31, 10)),
    ]);
    expect(out, hasLength(2));
  });

  test('two long messages in a row stay apart', () {
    final out = _combine([
      _M('Hans', '(1/2) A1..', _t(31)),
      _M('Hans', '(2/2) A2.', _t(31, 30)),
      _M('Hans', '(1/2) B1..', _t(32)),
      _M('Hans', '(2/2) B2.', _t(32, 30)),
    ]);
    expect(out.map((m) => m.text), ['A1 A2.', 'B1 B2.']);
  });

  test('parts further apart than the window are not combined', () {
    final out = _combine([
      _M('Hans', '(1/2) Gammel..', _t(0)),
      _M('Hans', '(2/2) Ny.', _t(30)),
    ]);
    expect(out, hasLength(2));
  });

  test('translations are combined when a part has one', () {
    final out = _combine([
      _M('Hans', '(1/2) Hei..', _t(31), translated: '(1/2) Hello..'),
      _M('Hans', '(2/2) verden.', _t(31, 20), translated: 'world.'),
    ]);
    expect(out.single.text, 'Hei verden.');
    expect(out.single.translated, 'Hello world.');
  });

  test('without parts the same list comes back', () {
    final input = [_M('Geir', 'Hei', _t(30))];
    expect(identical(_combine(input), input), isTrue);
  });

  test('own parts not sent yet get no missing marker', () {
    final out = _combine([
      _M('me', '(1/3) En..', _t(31)),
      _M('me', '(2/3) to..', _t(31, 30)),
    ]);
    expect(out.single.text, 'En to');
  });
}
