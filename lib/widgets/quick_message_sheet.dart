import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../screens/quick_messages_screen.dart';
import '../services/app_settings_service.dart';
import 'mesh_ui.dart';

/// Shows the quick messages and puts the chosen one in [controller] at the
/// cursor, ready to edit or send; text already in the field stays. "Edit quick messages" closes the sheet and opens the
/// page that manages them.
Future<void> showQuickMessageSheet(
  BuildContext context,
  TextEditingController controller, {
  FocusNode? focusNode,
}) async {
  final messages = context.read<AppSettingsService>().settings.quickMessages;
  final picked = await showMeshSheet<_Pick>(
    context,
    builder: (_) => _QuickMessageSheet(messages: messages),
  );
  if (picked == null || !context.mounted) return;
  if (picked.text case final text?) {
    controller.value = insertQuickMessage(controller.value, text);
    focusNode?.requestFocus();
  } else {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const QuickMessagesScreen()));
  }
}

/// A chosen message, or null text for "Edit quick messages".
class _Pick {
  final String? text;
  const _Pick(this.text);
}

class _QuickMessageSheet extends StatelessWidget {
  final List<String> messages;

  const _QuickMessageSheet({required this.messages});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BottomSheetHeader(
          title: l10n.quickMessages_title,
          subtitle: messages.isEmpty ? l10n.quickMessages_emptySubtitle : null,
        ),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.only(bottom: 8),
            children: [
              for (final message in messages)
                ListTile(
                  leading: const Icon(Icons.bolt_outlined),
                  title: Text(
                    message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => Navigator.pop(context, _Pick(message)),
                ),
              if (messages.isNotEmpty) const Divider(height: 1, indent: 16),
              ListTile(
                key: const ValueKey('quick_messages_edit'),
                leading: Icon(Icons.edit_outlined, color: scheme.primary),
                title: Text(
                  messages.isEmpty
                      ? l10n.quickMessages_add
                      : l10n.quickMessages_edit,
                  style: TextStyle(color: scheme.primary),
                ),
                onTap: () => Navigator.pop(context, const _Pick(null)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// [value] with [text] inserted at the cursor (replacing a selection), with
/// a space between it and words on either side. An empty field gets just
/// [text]; without a cursor it goes at the end.
TextEditingValue insertQuickMessage(TextEditingValue value, String text) {
  final current = value.text;
  final selection = value.selection;
  final start = selection.isValid ? selection.start : current.length;
  final end = selection.isValid ? selection.end : current.length;
  final before = current.substring(0, start);
  final after = current.substring(end);
  final lead = before.isEmpty || RegExp(r'\s$').hasMatch(before) ? '' : ' ';
  final trail = after.isEmpty || RegExp(r'^\s').hasMatch(after) ? '' : ' ';
  final inserted = '$lead$text$trail';
  return TextEditingValue(
    text: '$before$inserted$after',
    selection: TextSelection.collapsed(
      offset: before.length + lead.length + text.length,
    ),
  );
}
