import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../connector/meshcore_connector.dart';
import '../../l10n/l10n.dart';
import '../../models/channel.dart';
import '../../models/contact.dart';
import '../../services/simple_mode_service.dart';
import '../../theme/mesh_theme.dart';
import '../../widgets/mesh_ui.dart';
import '../../widgets/simple_mode_ui.dart';
import 'simple_search_screen.dart';
import 'simple_write_screen.dart';

/// Write, step 1 of 2: who to write to. Only the people and group chats an
/// adult picked, and "Find someone else" when free search is on.
class SimplePickRecipientScreen extends StatelessWidget {
  const SimplePickRecipientScreen({super.key});

  void _write(BuildContext context, {Contact? contact, Channel? channel}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SimpleWriteScreen(contact: contact, channel: channel),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final connector = context.watch<MeshCoreConnector>();
    final service = context.watch<SimpleModeService>();
    final contacts = service.allowedContacts(connector);
    final channels = service.allowedChannels(connector);
    final freeSearch = service.config.freeSearch;
    return SimpleModePage(
      overline: l10n.simpleMode_stepOf(1, 2),
      title: l10n.simpleMode_pickTitle,
      children: [
        if (contacts.isEmpty && channels.isEmpty && !freeSearch)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 8),
            child: Text(
              l10n.simpleMode_pickEmpty,
              textAlign: TextAlign.center,
              style: SimpleText.body(context),
            ),
          ),
        if (contacts.isNotEmpty)
          _TileGrid(
            children: [
              for (final contact in contacts)
                _RecipientTile(
                  label: contact.name,
                  leading: AvatarCircle(name: contact.name, size: 56),
                  onTap: () => _write(context, contact: contact),
                ),
            ],
          ),
        if (channels.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
            child: Semantics(
              header: true,
              child: Text(
                l10n.simpleMode_groupChats,
                style: SimpleText.label(context),
              ),
            ),
          ),
          _TileGrid(
            children: [
              for (final channel in channels)
                _RecipientTile(
                  label: channel.name,
                  leading: const AvatarCircle(
                    name: '',
                    size: 56,
                    icon: Icons.groups_outlined,
                  ),
                  onTap: () => _write(context, channel: channel),
                ),
            ],
          ),
        ],
        if (freeSearch) ...[
          const SizedBox(height: 24),
          SimplePrimaryButton(
            label: l10n.simpleMode_findOther,
            icon: Icons.search,
            outlined: true,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const SimpleSearchScreen(),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Two tiles a row, one on a narrow screen or at large text.
class _TileGrid extends StatelessWidget {
  final List<Widget> children;

  const _TileGrid({required this.children});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 12.0;
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final columns = constraints.maxWidth / scale >= 300 ? 2 : 1;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final child in children)
              SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

class _RecipientTile extends StatelessWidget {
  final String label;
  final Widget leading;
  final VoidCallback onTap;

  const _RecipientTile({
    required this.label,
    required this.leading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MeshRadii.lg),
        side: BorderSide(color: scheme.outlineVariant, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Semantics(
          button: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 128),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ExcludeSemantics(child: leading),
                  const SizedBox(height: 10),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: SimpleText.label(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
