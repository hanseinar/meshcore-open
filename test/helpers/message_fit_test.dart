import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/helpers/message_fit.dart';

bool Function(String) _bytes(int max) =>
    (part) => utf8.encode(part).length <= max;

void main() {
  test('text that fits is sent whole', () {
    expect(MessageFit.firstMessageEnd('kort tekst', _bytes(50)), 10);
    expect(MessageFit.messageCount('kort tekst', _bytes(50)), 1);
    expect(MessageFit.messageCount('   ', _bytes(50)), 0);
  });

  test('the first part ends between words and fits', () {
    const text = 'Dette er en lang tekst som ikke får plass i én melding.';
    final end = MessageFit.firstMessageEnd(text, _bytes(20));
    final head = text.substring(0, end).trim();
    expect(utf8.encode(head).length, lessThanOrEqualTo(20));
    expect(text[end], ' ');
    expect(head, 'Dette er en lang');
  });

  test('a line break near the end is preferred', () {
    final text = '${'a' * 14} bb\ncc ${'d' * 20}';
    final end = MessageFit.firstMessageEnd(text, _bytes(22));
    expect(text.substring(0, end), '${'a' * 14} bb');
  });

  test('a word longer than a message is cut, never a character', () {
    final text = 'æ' * 30;
    final end = MessageFit.firstMessageEnd(text, _bytes(21));
    expect(text.substring(0, end), 'æ' * 10);
  });

  test('message count covers all the text', () {
    final text = List.filled(40, 'ord').join(' ');
    final count = MessageFit.messageCount(text, _bytes(20));
    var rest = text;
    var sends = 0;
    while (rest.trim().isNotEmpty) {
      final end = MessageFit.firstMessageEnd(rest, _bytes(20));
      rest = rest.substring(end).trim();
      sends++;
    }
    expect(count, sends);
    expect(count, greaterThan(1));
  });

  test('a long draft is measured about one message at a time', () {
    final text = List.filled(800, 'ord').join(' '); // 3199 characters
    var encoded = 0;
    bool fits(String part) {
      encoded += part.length;
      return utf8.encode(part).length <= 150;
    }

    final end = MessageFit.firstMessageEnd(text, fits);
    expect(utf8.encode(text.substring(0, end).trim()).length, 150 - 3);
    // The full draft was checked once; the search itself stays near the
    // size of one message.
    expect(encoded - text.length, lessThan(150 * 20));
  });

  test('the same split as a plain binary search', () {
    int plain(String text, bool Function(String) fits) {
      final runes = text.runes.toList();
      var low = 0;
      var high = runes.length;
      while (low < high) {
        final mid = (low + high + 1) ~/ 2;
        if (fits(String.fromCharCodes(runes.take(mid)).trim())) {
          low = mid;
        } else {
          high = mid - 1;
        }
      }
      return low;
    }

    for (final max in [5, 20, 63, 64, 65, 127, 128, 129, 300]) {
      for (final text in [
        List.filled(200, 'ord').join(' '),
        'æ' * 400,
        'a' * 64,
        '${'b' * 63} c',
      ]) {
        final fits = _bytes(max);
        if (fits(text.trim())) continue;
        final head = String.fromCharCodes(text.runes.take(plain(text, fits)));
        final end = MessageFit.firstMessageEnd(text, fits);
        expect(end, lessThanOrEqualTo(head.length), reason: 'max $max');
        expect(
          text.substring(0, end).trim(),
          isNot(isEmpty),
          reason: 'max $max',
        );
        // Same longest start before the word break is chosen.
        if (!head.contains(RegExp(r'\s'))) expect(end, head.length);
      }
    }
  });
}
