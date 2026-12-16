import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/helpers/message_splitter.dart';

bool Function(String, int) _bytes(int max) =>
    (part, _) => utf8.encode(part).length <= max;

void main() {
  const words =
      'Dette er en lang melding som skal deles opp i flere deler fordi den '
      'ikke får plass i én melding på nettet vårt i Ryfylke og Rogaland.';

  test('fits in one message: no split', () {
    expect(
      MessageSplitter.split('kort', fits: _bytes(100), maxParts: 5),
      isNull,
    );
  });

  test('parts are numbered, fit, and all but the last end with ..', () {
    final result = MessageSplitter.split(
      words,
      fits: _bytes(50),
      maxParts: 10,
    )!;
    final n = result.parts.length;
    expect(n, greaterThan(1));
    for (var i = 0; i < n; i++) {
      final part = result.parts[i];
      expect(utf8.encode(part).length, lessThanOrEqualTo(50));
      expect(part.startsWith('(${i + 1}/$n) '), isTrue);
      expect(part.endsWith('..'), i < n - 1);
    }
  });

  test('breaks between words and loses no text', () {
    final result = MessageSplitter.split(
      words,
      fits: _bytes(50),
      maxParts: 10,
    )!;
    expect(result.chunks.join(' '), words);
    for (final chunk in result.chunks) {
      expect(chunk, isNot(startsWith(' ')));
      expect(chunk, isNot(endsWith(' ')));
    }
  });

  test('prefers a line break near the end of a part', () {
    final text = '${'a' * 30} bb\n${'c' * 30} dd';
    final result = MessageSplitter.split(
      text,
      fits: _bytes(46),
      maxParts: 5,
    )!;
    expect(result.chunks.first, '${'a' * 30} bb');
  });

  test('a word longer than a part is cut, not dropped', () {
    final text = 'x' * 120;
    final result = MessageSplitter.split(
      text,
      fits: _bytes(50),
      maxParts: 5,
    )!;
    expect(result.chunks.join(), text);
  });

  test('never splits a multi-byte character', () {
    final text = 'æøå ' * 40;
    final result = MessageSplitter.split(
      text,
      fits: _bytes(40),
      maxParts: 20,
    )!;
    expect(result.chunks.join(' ').replaceAll(RegExp(r'\s+'), ' '),
        text.trim());
    for (final part in result.parts) {
      expect(part.contains('�'), isFalse);
    }
  });

  test('more than maxParts gives null', () {
    expect(
      MessageSplitter.split(words, fits: _bytes(40), maxParts: 2),
      isNull,
    );
  });

  test('the first part can get less room', () {
    final result = MessageSplitter.split(
      words,
      fits: (part, index) =>
          utf8.encode(part).length <= (index == 0 ? 30 : 60),
      maxParts: 10,
    )!;
    expect(utf8.encode(result.parts.first).length, lessThanOrEqualTo(30));
    expect(result.chunks.join(' '), words);
  });

  test('ten or more parts are numbered with two digits that still fit', () {
    final text = List.filled(60, 'ord').join(' ');
    final result = MessageSplitter.split(
      text,
      fits: _bytes(24),
      maxParts: 30,
    )!;
    final n = result.parts.length;
    expect(n, greaterThanOrEqualTo(10));
    expect(result.parts.last.startsWith('($n/$n) '), isTrue);
    for (final part in result.parts) {
      expect(utf8.encode(part).length, lessThanOrEqualTo(24));
    }
  });
}
