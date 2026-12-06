import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

/// A row of names above the channel message field while `@` and the start
/// of a name are typed. A tap puts `@[name] ` in the text.
class MentionSuggestionBar extends StatelessWidget {
  final List<String> names;
  final ValueChanged<String> onPick;

  const MentionSuggestionBar({
    super.key,
    required this.names,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    final mention = context.l10n.channelParticipants_mention;
    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        itemCount: names.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final name = names[index];
          return Semantics(
            hint: mention,
            child: ActionChip(
              avatar: const Icon(Icons.alternate_email, size: 18),
              label: Text(name),
              onPressed: () => onPick(name),
            ),
          );
        },
      ),
    );
  }
}
