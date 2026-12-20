import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/widgets/quick_message_sheet.dart';

TextEditingValue _at(String text, int offset) => TextEditingValue(
  text: text,
  selection: TextSelection.collapsed(offset: offset),
);

void main() {
  test('an empty field gets the quick message', () {
    final v = insertQuickMessage(const TextEditingValue(), 'QRV');
    expect(v.text, 'QRV');
    expect(v.selection.baseOffset, 3);
  });

  test('a draft stays: the message goes in at the cursor', () {
    final v = insertQuickMessage(_at('lang tekst', 10), 'QRV');
    expect(v.text, 'lang tekst QRV');
    expect(v.selection.baseOffset, 14);
  });

  test('inserted between words with spaces on both sides', () {
    final v = insertQuickMessage(_at('hei der', 3), 'QRV');
    expect(v.text, 'hei QRV der');
  });

  test('a selection is replaced', () {
    final v = insertQuickMessage(
      const TextEditingValue(
        text: 'hei XX der',
        selection: TextSelection(baseOffset: 4, extentOffset: 6),
      ),
      'QRV',
    );
    expect(v.text, 'hei QRV der');
  });
}
