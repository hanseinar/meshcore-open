import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../connector/meshcore_connector.dart';
import '../../l10n/l10n.dart';
import '../../services/simple_mode_service.dart';
import '../../theme/mesh_theme.dart';
import '../../utils/contact_search.dart';
import '../../widgets/mesh_ui.dart';
import '../../widgets/simple_mode_ui.dart';
import 'simple_write_screen.dart';

/// "Find someone else", shown only when an adult turned on free search.
/// Lists people only, never repeaters, room servers or sensors.
class SimpleSearchScreen extends StatefulWidget {
  const SimpleSearchScreen({super.key});

  @override
  State<SimpleSearchScreen> createState() => _SimpleSearchScreenState();
}

class _SimpleSearchScreenState extends State<SimpleSearchScreen> {
  static const int _maxResults = 50;
  final TextEditingController _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final connector = context.watch<MeshCoreConnector>();
    final query = _query.text;
    final people =
        connector.contacts
            .where(SimpleModeService.isPerson)
            .where((contact) => matchesContactQuery(contact, query))
            .toList()
          ..sort((a, b) => compareContactQueryRank(a, b, query));
    final shown = people.take(_maxResults).toList();
    return SimpleModePage(
      title: l10n.simpleMode_searchTitle,
      children: [
        TextField(
          controller: _query,
          autofocus: true,
          style: SimpleText.body(context),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            labelText: l10n.simpleMode_searchHint,
            prefixIcon: const Icon(Icons.search, size: 28),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Text(
              l10n.simpleMode_searchEmpty,
              textAlign: TextAlign.center,
              style: SimpleText.body(context),
            ),
          ),
        for (final contact in shown)
          Padding(
            key: ValueKey(contact.publicKeyHex),
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: scheme.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(MeshRadii.lg),
                side: BorderSide(color: scheme.outlineVariant, width: 2),
              ),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                minTileHeight: 72,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: AvatarCircle(name: contact.name, size: 48),
                title: Text(contact.name, style: SimpleText.label(context)),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SimpleWriteScreen(contact: contact),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
