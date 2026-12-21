import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../connector/meshcore_connector.dart';
import '../../l10n/l10n.dart';
import '../../services/simple_mode_service.dart';
import '../../theme/mesh_theme.dart';
import '../../widgets/mesh_ui.dart';
import '../../widgets/simple_mode_ui.dart';
import 'simple_conversation_screen.dart';

/// Simple Mode inbox: one row per person or group chat, the one with the
/// newest message first. A tap opens the whole conversation, so a reply
/// shows under the message it answers.
class SimpleInboxScreen extends StatelessWidget {
  const SimpleInboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final connector = context.watch<MeshCoreConnector>();
    final service = context.watch<SimpleModeService>();
    final conversations = service.conversations(connector);
    return SimpleModePage(
      title: l10n.simpleMode_messages,
      children: [
        if (conversations.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 8),
            child: Column(
              children: [
                Icon(
                  Icons.mark_chat_unread_outlined,
                  size: 64,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.simpleMode_inboxEmptyTitle,
                  textAlign: TextAlign.center,
                  style: SimpleText.label(context),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.simpleMode_inboxEmptySubtitle,
                  textAlign: TextAlign.center,
                  style: SimpleText.meta(context),
                ),
              ],
            ),
          )
        else
          for (final conversation in conversations)
            Padding(
              key: ValueKey(conversation.id),
              padding: const EdgeInsets.only(bottom: 14),
              child: _ConversationCard(conversation: conversation),
            ),
      ],
    );
  }
}

class _ConversationCard extends StatelessWidget {
  final SimpleConversationSummary conversation;

  const _ConversationCard({required this.conversation});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final contact = conversation.contact;
    final channel = conversation.channel;
    final title = channel != null
        ? l10n.simpleMode_groupLabel(channel.name)
        : contact!.name;
    final hasNew = conversation.unread > 0;
    final String preview;
    if (conversation.lastOutgoing) {
      preview = l10n.simpleMode_youWrote(conversation.lastText);
    } else if (conversation.lastSender != null) {
      preview = '${conversation.lastSender}: ${conversation.lastText}';
    } else {
      preview = conversation.lastText;
    }
    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MeshRadii.lg),
        side: BorderSide(
          color: hasNew ? scheme.primary : scheme.outlineVariant,
          width: 2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                SimpleConversationScreen(contact: contact, channel: channel),
          ),
        ),
        child: Semantics(
          button: true,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: channel != null
                      ? const AvatarCircle(
                          name: '',
                          size: 48,
                          icon: Icons.groups_outlined,
                        )
                      : AvatarCircle(name: contact!.name, size: 48),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        children: [
                          Text(title, style: SimpleText.label(context)),
                          Text(
                            simpleTimeLabel(context, conversation.time),
                            style: SimpleText.meta(context),
                          ),
                        ],
                      ),
                      if (hasNew)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Row(
                            children: [
                              Icon(
                                Icons.fiber_manual_record,
                                size: 14,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  l10n.simpleMode_newCount(conversation.unread),
                                  style: SimpleText.meta(context).copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 8),
                      Text(
                        preview,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: SimpleText.body(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right,
                  size: 32,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
