import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:meshcore_open/helpers/mention_suggestions.dart';

TextEditingValue _at(String text, [int? cursor]) => TextEditingValue(
  text: text,
  selection: TextSelection.collapsed(offset: cursor ?? text.length),
);

void main() {
  group('activeMentionQuery', () {
    test('finds @ and letters at the start and after a space', () {
      expect(activeMentionQuery(_at('@'))!.query, '');
      expect(activeMentionQuery(_at('@Han'))!.query, 'Han');
      final mid = activeMentionQuery(_at('Hei @ol'))!;
      expect(mid.start, 4);
      expect(mid.query, 'ol');
    });

    test('ignores e-mail addresses, finished names and existing mentions', () {
      expect(activeMentionQuery(_at('post@example')), isNull);
      expect(activeMentionQuery(_at('@Hans ')), isNull);
      expect(activeMentionQuery(_at('@[Hans] ')), isNull);
      expect(activeMentionQuery(_at('@[Ha')), isNull);
      expect(activeMentionQuery(_at('no at sign')), isNull);
    });

    test('follows the cursor, not the end of the text', () {
      final value = _at('@An hei', 3);
      expect(activeMentionQuery(value)!.query, 'An');
      expect(activeMentionQuery(_at('@An hei', 7)), isNull);
    });

    test('needs a collapsed selection', () {
      const value = TextEditingValue(
        text: '@An',
        selection: TextSelection(baseOffset: 1, extentOffset: 3),
      );
      expect(activeMentionQuery(value), isNull);
    });
  });

  group('mentionSuggestions', () {
    const names = ['Kari', 'HE02-Hans1ar-Remote', 'Ola', 'hans', 'Kari'];

    test('prefix matches first, then contains, case ignored', () {
      expect(mentionSuggestions('ha', names), ['hans', 'HE02-Hans1ar-Remote']);
      expect(mentionSuggestions('HE', names), ['HE02-Hans1ar-Remote']);
    });

    test('an empty query offers everyone once, in the given order', () {
      expect(mentionSuggestions('', names), [
        'Kari',
        'HE02-Hans1ar-Remote',
        'Ola',
        'hans',
      ]);
    });

    test('leaves out the own name and keeps the limit', () {
      expect(mentionSuggestions('', names, selfName: 'ola'), [
        'Kari',
        'HE02-Hans1ar-Remote',
        'hans',
      ]);
      expect(mentionSuggestions('', names, limit: 2), hasLength(2));
    });
  });

  group('insertMention', () {
    test('replaces the typed @name and puts the cursor after it', () {
      final value = _at('Hei @ha');
      final mention = activeMentionQuery(value)!;
      final result = insertMention(value, mention, 'hans');
      expect(result.text, 'Hei @[hans] ');
      expect(result.selection.baseOffset, result.text.length);
    });

    test('keeps the text after the cursor without a double space', () {
      final value = _at('@ha kom', 3);
      final mention = activeMentionQuery(value)!;
      final result = insertMention(value, mention, 'hans');
      expect(result.text, '@[hans] kom');
      expect(result.selection.baseOffset, 8);
    });
  });
}
