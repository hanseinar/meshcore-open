import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../l10n/l10n.dart';
import '../services/simple_mode_service.dart';
import '../utils/contact_search.dart';
import '../widgets/adaptive_app_bar_title.dart';
import '../widgets/empty_state.dart';
import '../widgets/mesh_nav_tile.dart';
import '../widgets/mesh_ui.dart';

/// Shows the search field once a list is longer than this.
const int _searchFrom = 8;

/// Advanced Mode: tick the people Simple Mode shows. People only, never
/// repeaters, room servers or sensors.
class SimpleModeContactsScreen extends StatefulWidget {
  const SimpleModeContactsScreen({super.key});

  @override
  State<SimpleModeContactsScreen> createState() =>
      _SimpleModeContactsScreenState();
}

class _SimpleModeContactsScreenState extends State<SimpleModeContactsScreen> {
  final TextEditingController _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final connector = context.watch<MeshCoreConnector>();
    final service = context.watch<SimpleModeService>();
    final everyone = connector.contacts
        .where(SimpleModeService.isPerson)
        .toList();
    final query = _query.text;
    final people =
        everyone
            .where((contact) => matchesContactQuery(contact, query))
            .toList()
          ..sort((a, b) => compareContactQueryRank(a, b, query));
    final keys = [for (final contact in people) contact.publicKeyHex];
    final ticked = keys.where(service.config.contactKeys.contains).length;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: AdaptiveAppBarTitle(l10n.simpleMode_contactsTitle),
      ),
      body: everyone.isEmpty
          ? EmptyState(
              icon: Icons.person_off_outlined,
              title: l10n.simpleMode_contactsEmpty,
            )
          : MeshSettingsTileTheme(
              child: ListView(
                padding: const EdgeInsets.only(top: 8, bottom: 24),
                children: [
                  MeshInfoCard(l10n.simpleMode_contactsInfo),
                  if (everyone.length > _searchFrom)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: TextField(
                        controller: _query,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: l10n.simpleMode_searchContacts,
                          prefixIcon: const Icon(Icons.search),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  const SizedBox(height: 8),
                  if (people.length > 1)
                    _SelectAllCard(
                      ticked: ticked,
                      total: people.length,
                      onChanged: (all) => service.setContactsAllowed(keys, all),
                    ),
                  MeshCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (var i = 0; i < people.length; i++) ...[
                          if (i > 0) const Divider(height: 1, indent: 16),
                          _PickRow(
                            key: ValueKey(people[i].publicKeyHex),
                            icon: Icons.person_outline,
                            title: people[i].name,
                            allowedText: l10n.simpleMode_allowedContact,
                            value: service.config.contactKeys.contains(
                              people[i].publicKeyHex,
                            ),
                            onChanged: (value) => service.setContactAllowed(
                              people[i].publicKeyHex,
                              value,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// Advanced Mode: tick the group chats Simple Mode shows.
class SimpleModeChannelsScreen extends StatelessWidget {
  const SimpleModeChannelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final connector = context.watch<MeshCoreConnector>();
    final service = context.watch<SimpleModeService>();
    final channels = connector.channels
        .where(SimpleModeService.isPickableChannel)
        .toList();
    final ids = [for (final channel in channels) channel.storageId!];
    final ticked = ids.where(service.config.channelIds.contains).length;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: AdaptiveAppBarTitle(l10n.simpleMode_channelsTitle),
      ),
      body: channels.isEmpty
          ? EmptyState(
              icon: Icons.forum_outlined,
              title: l10n.simpleMode_channelsEmpty,
            )
          : MeshSettingsTileTheme(
              child: ListView(
                padding: const EdgeInsets.only(top: 8, bottom: 24),
                children: [
                  MeshInfoCard(l10n.simpleMode_channelsInfo),
                  const SizedBox(height: 8),
                  if (channels.length > 1)
                    _SelectAllCard(
                      ticked: ticked,
                      total: channels.length,
                      onChanged: (all) => service.setChannelsAllowed(ids, all),
                    ),
                  MeshCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (var i = 0; i < channels.length; i++) ...[
                          if (i > 0) const Divider(height: 1, indent: 16),
                          _PickRow(
                            key: ValueKey(ids[i]),
                            icon: Icons.groups_outlined,
                            title: channels[i].name,
                            allowedText: l10n.simpleMode_allowedChannel,
                            value: service.config.channelIds.contains(ids[i]),
                            onChanged: (value) =>
                                service.setChannelAllowed(ids[i], value),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// Tristate "Select All" row in its own card, as in Create Backup.
class _SelectAllCard extends StatelessWidget {
  final int ticked;
  final int total;
  final ValueChanged<bool> onChanged;

  const _SelectAllCard({
    required this.ticked,
    required this.total,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final bool? value = ticked == 0
        ? false
        : ticked == total
        ? true
        : null;
    return MeshCard(
      padding: EdgeInsets.zero,
      child: CheckboxListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        secondary: const Icon(Icons.select_all, size: 24),
        title: Text(context.l10n.chat_selectAll),
        tristate: true,
        value: value,
        onChanged: (_) => onChanged(ticked != total),
      ),
    );
  }
}

/// One contact or group chat with a line that says what ticking it means.
class _PickRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String allowedText;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _PickRow({
    super.key,
    required this.icon,
    required this.title,
    required this.allowedText,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      secondary: Icon(icon, size: 24),
      title: Text(title),
      subtitle: Text(value ? allowedText : context.l10n.simpleMode_hiddenItem),
      value: value,
      onChanged: (checked) => onChanged(checked ?? false),
    );
  }
}
