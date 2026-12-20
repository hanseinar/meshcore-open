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
}
