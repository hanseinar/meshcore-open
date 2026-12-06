import 'package:flutter/services.dart';

/// The `@name` being typed at the cursor in a channel message field.
class MentionQuery {
  /// Index of the `@` in the text.
  final int start;

  /// What follows the `@` up to the cursor; may be empty.
  final String query;

  const MentionQuery({required this.start, required this.query});
}

/// The most names offered at a time.
const int maxMentionSuggestions = 6;

/// The `@name` being typed when the cursor sits right after `@` and letters
/// with no space, and the `@` starts the text or follows a space. An
/// existing `@[name]` mention is never matched again.
MentionQuery? activeMentionQuery(TextEditingValue value) {
  final selection = value.selection;
  if (!selection.isValid || !selection.isCollapsed) return null;
  final text = value.text;
  final cursor = selection.baseOffset;
  if (cursor < 1 || cursor > text.length) return null;
  final before = text.substring(0, cursor);
  final at = before.lastIndexOf('@');
  if (at < 0) return null;
  if (at > 0 && !_isSpace(before.codeUnitAt(at - 1))) return null;
  final query = before.substring(at + 1);
  if (query.startsWith('[')) return null;
  if (query.length > 32) return null;
  for (final unit in query.codeUnits) {
    if (_isSpace(unit)) return null;
  }
  return MentionQuery(start: at, query: query);
}

bool _isSpace(int unit) =>
    unit == 0x20 || unit == 0x0A || unit == 0x0D || unit == 0x09;

/// Names for [query], in order: names that start with it before names that
/// only contain it, case ignored. [names] comes ordered by relevance (people
/// who wrote in the channel lately first); duplicates and [selfName] are
/// left out.
List<String> mentionSuggestions(
  String query,
  Iterable<String> names, {
  String? selfName,
  int limit = maxMentionSuggestions,
}) {
  final needle = query.toLowerCase();
  final self = selfName?.trim().toLowerCase();
  final seen = <String>{};
  final starts = <String>[];
  final contains = <String>[];
  for (final raw in names) {
    final name = raw.trim();
    if (name.isEmpty) continue;
    final key = name.toLowerCase();
    if (key == self || !seen.add(key)) continue;
    if (needle.isEmpty || key.startsWith(needle)) {
      starts.add(name);
    } else if (key.contains(needle)) {
      contains.add(name);
    }
  }
  return [...starts, ...contains].take(limit).toList();
}

/// [value] with the typed `@query` replaced by `@[name] `, cursor after it.
TextEditingValue insertMention(
  TextEditingValue value,
  MentionQuery mention,
  String name,
) {
  final text = value.text;
  final end = value.selection.baseOffset;
  final inserted = '@[$name] ';
  var after = text.substring(end);
  // Avoid a double space when the cursor already had one after it.
  if (after.startsWith(' ')) after = after.substring(1);
  final result = text.substring(0, mention.start) + inserted + after;
  return TextEditingValue(
    text: result,
    selection: TextSelection.collapsed(
      offset: mention.start + inserted.length,
    ),
  );
}
