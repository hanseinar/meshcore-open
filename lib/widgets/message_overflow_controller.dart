import 'package:flutter/material.dart';

/// A message field controller that marks text beyond the first message.
///
/// [firstMessageEndOf] says where the first message of the current text
/// ends (see `MessageFit.firstMessageEnd`). Text after that point is drawn on
/// a highlighted background, so the user sees what Send sends now and what
/// stays in the field. The keyboard's composing underline is kept.
class MessageOverflowController extends TextEditingController {
  MessageOverflowController({super.text});

  int Function(String text)? firstMessageEndOf;

  /// Where the first message ends, or null when all of the text fits.
  int? overflowStart() {
    final end = firstMessageEndOf?.call(text);
    if (end == null || end >= text.length) return null;
    if (text.substring(end).trim().isEmpty) return null;
    return end;
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final split = overflowStart();
    if (split == null) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    final scheme = Theme.of(context).colorScheme;
    final overflowStyle = TextStyle(
      backgroundColor: scheme.errorContainer,
      color: scheme.onErrorContainer,
    );
    final composing = withComposing && value.isComposingRangeValid
        ? value.composing
        : TextRange.empty;
    final cuts =
        <int>{
            0,
            split,
            text.length,
            if (composing.isValid) ...[composing.start, composing.end],
          }.where((i) => i >= 0 && i <= text.length).toList()
          ..sort();
    final children = <TextSpan>[];
    for (var i = 0; i + 1 < cuts.length; i++) {
      final a = cuts[i];
      final b = cuts[i + 1];
      if (a == b) continue;
      var segmentStyle = a >= split ? overflowStyle : null;
      if (composing.isValid && a >= composing.start && b <= composing.end) {
        segmentStyle = (segmentStyle ?? const TextStyle()).copyWith(
          decoration: TextDecoration.underline,
        );
      }
      children.add(TextSpan(text: text.substring(a, b), style: segmentStyle));
    }
    return TextSpan(style: style, children: children);
  }
}
