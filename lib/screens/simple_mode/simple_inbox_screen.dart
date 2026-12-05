import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../connector/meshcore_connector.dart';
import '../../l10n/l10n.dart';
import '../../services/simple_mode_service.dart';
import '../../theme/mesh_theme.dart';
import '../../widgets/simple_mode_ui.dart';
import 'simple_write_screen.dart';

/// Simple Mode inbox: received messages, newest first, each with a large
/// Reply button. No maps, routes or menus.
///
/// What is shown here is marked read when the page closes, so "New" stays
/// on the messages while the user reads them.
class SimpleInboxScreen extends StatefulWidget {
  const SimpleInboxScreen({super.key});

  @override
  State<SimpleInboxScreen> createState() => _SimpleInboxScreenState();
}

class _SimpleInboxScreenState extends State<SimpleInboxScreen> {
  late final MeshCoreConnector _connector;
  late final SimpleModeService _service;

  @override
  void initState() {
    super.initState();
    _connector = context.read<MeshCoreConnector>();
    _service = context.read<SimpleModeService>();
  }

  @override
  void dispose() {
    _service.markInboxRead(_connector);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final connector = context.watch<MeshCoreConnector>();
    final service = context.watch<SimpleModeService>();
    final entries = service.inbox(connector);
    return SimpleModePage(
      title: l10n.simpleMode_messages,
      children: [
        if (entries.isEmpty)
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
          for (final entry in entries)
            Padding(
              key: ValueKey(entry.id),
              padding: const EdgeInsets.only(bottom: 14),
              child: _InboxCard(entry: entry),
            ),
      ],
    );
  }
}

class _InboxCard extends StatelessWidget {
  final SimpleInboxEntry entry;

  const _InboxCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final channel = entry.channel;
    final title = channel != null
        ? l10n.simpleMode_groupLabel(channel.name)
        : entry.sender;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(MeshRadii.lg),
        border: Border.all(
          color: entry.isNew ? scheme.primary : scheme.outlineVariant,
          width: 2,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Text(title, style: SimpleText.label(context)),
                    Text(
                      simpleTimeLabel(context, entry.time),
                      style: SimpleText.meta(context),
                    ),
                  ],
                ),
                if (entry.isNew)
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
                        Text(
                          l10n.simpleMode_new,
                          style: SimpleText.meta(context).copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (channel != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      l10n.simpleMode_groupFrom(entry.sender),
                      style: SimpleText.meta(context),
                    ),
                  ),
                const SizedBox(height: 10),
                Text(entry.text, style: SimpleText.body(context)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SimplePrimaryButton(
            label: l10n.simpleMode_reply,
            icon: Icons.reply,
            outlined: !entry.isNew,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SimpleWriteScreen(
                  contact: entry.contact,
                  channel: entry.channel,
                  showStep: false,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
