import 'message_splitter.dart';

/// One numbered part of a long message, "(n/m) text".
class MessagePart {
  const MessagePart({
    required this.number,
    required this.total,
    required this.body,
  });

  /// One-based part number.
  final int number;
  final int total;

  /// The text without number and continuation mark.
  final String body;

  static final RegExp _pattern = RegExp(r'^\((\d{1,2})/(\d{1,2})\) ');

  /// The part [text] is, or null when it is not a numbered part.
  static MessagePart? parse(String text) {
    final match = _pattern.firstMatch(text);
    if (match == null) return null;
    final number = int.parse(match.group(1)!);
    final total = int.parse(match.group(2)!);
    if (total < 2 || total > 20 || number < 1 || number > total) return null;
    var body = text.substring(match.end);
    if (number < total && body.endsWith(MessageSplitter.continuation)) {
      body = body.substring(
        0,
        body.length - MessageSplitter.continuation.length,
      );
    }
    return MessagePart(number: number, total: total, body: body.trim());
  }
}

/// Shows the parts of a long message as one message.
///
/// Parts from the same sender with the same total, sent within [window] of
/// each other, form one message. A part number already in a group starts a
/// new one, so two long messages in a row stay apart. The parts are put in
/// number order whatever order they arrived in, and a missing part is shown
/// by [missingText]. Our own messages get no marker: a part we have not
/// sent yet is still on its way, and the send banner shows how it goes.
/// The combined message takes the place of the part that
/// arrived last, so new text shows where new messages do.
///
/// Only the display changes: every part stays stored on its own. A single
/// part on its own is shown as it is.
class MessagePartCombiner {
  MessagePartCombiner._();

  /// Longest span between the first and the last part of one message.
  static const Duration window = Duration(minutes: 10);

  static List<T> combine<T>(
    List<T> messages, {
    required String Function(T) textOf,
    required String? Function(T) translatedTextOf,
    required String Function(T) senderOf,
    required DateTime Function(T) sentAtOf,
    required T Function(T anchor, String text, String? translatedText) withText,
    required String Function(int number, int total) missingText,
    bool Function(T)? isOwn,
  }) {
    final groups = <_Group<T>>[];
    final groupOf = <int, _Group<T>>{};
    final open = <String, List<_Group<T>>>{};

    for (var i = 0; i < messages.length; i++) {
      final message = messages[i];
      final part = MessagePart.parse(textOf(message));
      if (part == null) continue;
      final key = '${senderOf(message)}\u0000${part.total}';
      final sentAt = sentAtOf(message);
      _Group<T>? target;
      for (final group in open[key] ?? const []) {
        if (group.parts.containsKey(part.number)) continue;
        if (sentAt.difference(group.firstSentAt).abs() > window) continue;
        target = group;
        break;
      }
      if (target == null) {
        target = _Group<T>(
          total: part.total,
          firstSentAt: sentAt,
          own: isOwn?.call(message) ?? false,
        );
        groups.add(target);
        open.putIfAbsent(key, () => []).add(target);
      }
      target.parts[part.number] = (index: i, part: part, message: message);
      target.lastIndex = i;
      groupOf[i] = target;
    }

    if (!groups.any((g) => g.parts.length >= 2)) return messages;

    final out = <T>[];
    for (var i = 0; i < messages.length; i++) {
      final group = groupOf[i];
      if (group == null || group.parts.length < 2) {
        out.add(messages[i]);
        continue;
      }
      if (group.lastIndex != i) continue;

      final texts = <String>[];
      final translations = <String>[];
      var anyTranslation = false;
      for (var n = 1; n <= group.total; n++) {
        final entry = group.parts[n];
        if (entry == null) {
          if (group.own) continue;
          final missing = missingText(n, group.total);
          texts.add(missing);
          translations.add(missing);
          continue;
        }
        texts.add(entry.part.body);
        final translated = translatedTextOf(entry.message);
        if (translated != null && translated.isNotEmpty) {
          anyTranslation = true;
          translations.add(MessagePart.parse(translated)?.body ?? translated);
        } else {
          translations.add(entry.part.body);
        }
      }
      out.add(
        withText(
          messages[i],
          texts.join(' '),
          anyTranslation ? translations.join(' ') : null,
        ),
      );
    }
    return out;
  }
}

class _Group<T> {
  _Group({
    required this.total,
    required this.firstSentAt,
    required this.own,
  });

  final int total;
  final bool own;
  final DateTime firstSentAt;
  final Map<int, ({int index, MessagePart part, T message})> parts = {};
  int lastIndex = -1;
}
