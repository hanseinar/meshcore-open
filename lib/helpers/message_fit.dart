/// The most messages' worth of text the message field accepts.
const int kMessageDraftMaxMessages = 20;

/// How much of a draft fits in one mesh message.
///
/// Text longer than one message is not split or queued: the user sends the
/// part that fits, and the rest stays in the field for the next send.
class MessageFit {
  MessageFit._();

  /// Where the first message of [text] ends, as an index into [text].
  ///
  /// [text].length when all of it fits. Otherwise the end of the longest
  /// start that [fits], moved back to a line break near its end or else to
  /// the last space, so no word is cut. A single word longer than a whole
  /// message is cut where it must be. Never splits a character.
  static int firstMessageEnd(String text, bool Function(String part) fits) {
    if (fits(text.trim())) return text.length;

    // Binary search on code points, so no character is split.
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
    final head = String.fromCharCodes(runes.take(low));
    if (head.trim().isEmpty) return head.length;

    // Ignore whitespace the draft starts with when looking for a break.
    final start = head.length - head.trimLeft().length;
    final newline = head.lastIndexOf('\n');
    if (newline > start && newline >= head.length * 2 ~/ 3) return newline;
    final space = head.lastIndexOf(RegExp(r'\s'));
    if (space > start) return space;
    return head.length;
  }

  /// How many messages [text] needs when each send takes the part that
  /// fits. 0 for empty text. Stops counting at [limit].
  static int messageCount(
    String text,
    bool Function(String part) fits, {
    int limit = 99,
  }) {
    var rest = text.trim();
    var count = 0;
    while (rest.isNotEmpty && count < limit) {
      final end = firstMessageEnd(rest, fits);
      if (end <= 0) return limit;
      count++;
      rest = rest.substring(end).trim();
    }
    return count;
  }
}
