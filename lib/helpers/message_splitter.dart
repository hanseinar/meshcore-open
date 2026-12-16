/// Splits text that is too long for one mesh message into numbered parts.
///
/// Every part starts with its number, "(1/3) ", and every part but the last
/// ends with "..", so a reader sees that more follows. Text is broken at a
/// line break when one is near the end of a part, otherwise between words,
/// and only inside a word when that word alone does not fit.
class MessageSplitter {
  MessageSplitter._();

  /// Marks a part that more text follows.
  static const String continuation = '..';

  /// Splits [text] into numbered parts that each pass [fits].
  ///
  /// [fits] gets the finished part (with number and continuation mark) and
  /// its zero-based index, so a caller can count encoded bytes or give the
  /// first part less room (for example for a reply prefix).
  ///
  /// Returns the raw chunks and the numbered parts, or null when [text]
  /// needs more than [maxParts] parts or a part cannot fit at all.
  static SplitResult? split(
    String text, {
    required bool Function(String part, int index) fits,
    required int maxParts,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty || maxParts < 1) return null;

    // The number's width depends on the count, so split again until the
    // count it was built for is the count it gives.
    var assumed = 2;
    for (var round = 0; round < 4; round++) {
      final chunks = _chunks(trimmed, assumed, fits, maxParts);
      if (chunks == null) return null;
      if (chunks.length == assumed || chunks.length < 2) {
        return _result(chunks, fits);
      }
      if (chunks.length < assumed &&
          chunks.length.toString().length == assumed.toString().length) {
        // A shorter count of the same width fits the same budget.
        return _result(chunks, fits);
      }
      assumed = chunks.length;
    }
    return null;
  }

  /// The numbered form of one chunk.
  static String number(String chunk, int index, int total) {
    final more = index < total - 1 ? continuation : '';
    return '(${index + 1}/$total) $chunk$more';
  }

  static SplitResult? _result(
    List<String> chunks,
    bool Function(String, int) fits,
  ) {
    if (chunks.length < 2) return null;
    final total = chunks.length;
    final parts = [
      for (var i = 0; i < total; i++) number(chunks[i], i, total),
    ];
    for (var i = 0; i < total; i++) {
      if (!fits(parts[i], i)) return null;
    }
    return SplitResult(chunks: chunks, parts: parts);
  }

  static List<String>? _chunks(
    String text,
    int total,
    bool Function(String, int) fits,
    int maxParts,
  ) {
    final chunks = <String>[];
    var rest = text;
    while (rest.isNotEmpty) {
      if (chunks.length >= maxParts) return null;
      final index = chunks.length;
      // The last part carries no continuation mark; try that first.
      if (fits(_asLast(rest, index, total), index)) {
        chunks.add(rest);
        break;
      }
      final cut = _longestFit(rest, index, total, fits);
      if (cut <= 0) return null;
      chunks.add(rest.substring(0, cut).trimRight());
      rest = rest.substring(cut).trimLeft();
    }
    return chunks;
  }

  static String _asLast(String chunk, int index, int total) =>
      '(${index + 1}/$total) $chunk';

  /// The end of the longest prefix of [rest] that fits as a non-final part,
  /// moved back to a line break or a space where there is one.
  static int _longestFit(
    String rest,
    int index,
    int total,
    bool Function(String, int) fits,
  ) {
    final runes = rest.runes.toList();
    // Binary search on code points, so no character is ever split.
    var low = 0;
    var high = runes.length;
    while (low < high) {
      final mid = (low + high + 1) ~/ 2;
      final candidate = String.fromCharCodes(runes.take(mid)).trimRight();
      if (fits('(${index + 1}/$total) $candidate$continuation', index)) {
        low = mid;
      } else {
        high = mid - 1;
      }
    }
    if (low == 0) return 0;
    final head = String.fromCharCodes(runes.take(low));
    if (low == runes.length) return head.length;

    // Prefer a line break in the last third, then any space.
    final newline = head.lastIndexOf('\n');
    if (newline > 0 && newline >= head.length * 2 ~/ 3) return newline;
    final space = head.lastIndexOf(RegExp(r'\s'));
    if (space > 0) return space;
    return head.length;
  }
}

class SplitResult {
  const SplitResult({required this.chunks, required this.parts});

  /// The text of each part without number or continuation mark.
  final List<String> chunks;

  /// The parts as they are sent.
  final List<String> parts;
}
