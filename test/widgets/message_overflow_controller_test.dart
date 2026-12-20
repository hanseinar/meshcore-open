import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/widgets/message_overflow_controller.dart';

void main() {
  testWidgets('text past the first message is marked', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      ),
    );
    final controller = MessageOverflowController(text: 'abc def ghi')
      ..firstMessageEndOf = (_) => 7;
    final span = controller.buildTextSpan(
      context: context,
      withComposing: false,
    );
    final parts = span.children!.cast<TextSpan>();
    expect(parts.map((p) => p.text).join(), 'abc def ghi');
    expect(parts.first.text, 'abc def');
    expect(parts.first.style, isNull);
    expect(parts.last.style?.backgroundColor, isNotNull);
  });

  testWidgets('text that fits is drawn as usual', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      ),
    );
    final controller = MessageOverflowController(text: 'abc')
      ..firstMessageEndOf = (t) => t.length;
    final span = controller.buildTextSpan(
      context: context,
      withComposing: false,
    );
    expect(span.children, isNull);
    expect(span.text, 'abc');
  });
}
