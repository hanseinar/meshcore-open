import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n.dart';
import '../services/simple_mode_service.dart';
import '../utils/main_navigation.dart';
import '../widgets/adaptive_app_bar_title.dart';
import '../widgets/confirm_clear_dialog.dart';
import '../widgets/mesh_nav_tile.dart';
import '../widgets/mesh_ui.dart';
import 'simple_mode_change_pin_screen.dart';
import 'simple_mode_pick_screens.dart';

/// What Simple Mode will show, in words: the counts and both options.
String simpleModeSummary(
  AppLocalizations l10n,
  SimpleModeService service,
  MeshCoreConnector connector,
) {
  final contacts = service.allowedContacts(connector).length;
  final groups = service.allowedChannels(connector).length;
  final config = service.config;
  return [
    l10n.simpleMode_summaryLists(contacts, groups),
    config.freeSearch
        ? l10n.simpleMode_summarySearchOn
        : l10n.simpleMode_summarySearchOff,
    config.showUnknown
        ? l10n.simpleMode_summaryUnknownOn
        : l10n.simpleMode_summaryUnknownOff,
    if (contacts == 0 && groups == 0 && !config.freeSearch)
      l10n.simpleMode_summaryEmpty,
  ].join('\n');
}

/// Asks before switching to Simple Mode, with the summary, then switches.
Future<void> confirmSwitchToSimpleMode(BuildContext context) async {
  final l10n = context.l10n;
  final service = context.read<SimpleModeService>();
  final summary = simpleModeSummary(
    l10n,
    service,
    context.read<MeshCoreConnector>(),
  );
  final confirmed = await showConfirmClearDialog(
    context,
    title: l10n.simpleMode_switchConfirmTitle,
    message: '$summary\n\n${l10n.simpleMode_switchBackNote}',
    confirmLabel: l10n.simpleMode_switch,
    warning: true,
  );
  if (!confirmed || !context.mounted) return;
  await service.setSimple(true);
  if (!context.mounted) return;
  showMainHome(context);
}

/// Advanced Mode page where an adult decides what Simple Mode shows.
/// Stored only in the app, so every change applies at once.
class SimpleModeSetupScreen extends StatelessWidget {
  const SimpleModeSetupScreen({super.key});

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final connector = context.watch<MeshCoreConnector>();
    final service = context.watch<SimpleModeService>();
    final hasRadio = service.hasRadio;
    final config = service.config;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: AdaptiveAppBarTitle(l10n.simpleMode_title),
      ),
      body: MeshSettingsTileTheme(
        child: ListView(
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          children: [
            MeshInfoCard(
              hasRadio
                  ? simpleModeSummary(l10n, service, connector)
                  : l10n.simpleMode_noRadio,
            ),
            const SizedBox(height: 8),
            MeshCard(
              padding: EdgeInsets.zero,
              child: MeshNavTile(
                icon: Icons.child_care_outlined,
                title: l10n.simpleMode_switchToSimple,
                subtitle: l10n.simpleMode_switchToSimpleSubtitle,
                onTap: () => confirmSwitchToSimpleMode(context),
              ),
            ),
            SectionHeader(l10n.simpleMode_whoSection),
            const SimpleModeListsCard(),
            SectionHeader(l10n.simpleMode_optionsSection),
            MeshCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    secondary: const Icon(
                      Icons.person_search_outlined,
                      size: 24,
                    ),
                    title: Text(l10n.simpleMode_freeSearch),
                    subtitle: Text(l10n.simpleMode_freeSearchSubtitle),
                    value: config.freeSearch,
                    onChanged: hasRadio ? service.setFreeSearch : null,
                  ),
                  const Divider(height: 1, indent: 16),
                  SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    secondary: const Icon(
                      Icons.mark_unread_chat_alt_outlined,
                      size: 24,
                    ),
                    title: Text(l10n.simpleMode_showUnknown),
                    subtitle: Text(l10n.simpleMode_showUnknownSubtitle),
                    value: config.showUnknown,
                    onChanged: hasRadio ? service.setShowUnknown : null,
                  ),
                ],
              ),
            ),
            SectionHeader(l10n.simpleMode_pinSection),
            MeshCard(
              padding: EdgeInsets.zero,
              child: MeshNavTile(
                icon: Icons.pin_outlined,
                title: l10n.simpleMode_changePin,
                subtitle: service.isDefaultPin
                    ? l10n.simpleMode_changePinSubtitleDefault
                    : l10n.simpleMode_changePinSubtitle,
                onTap: () => _push(context, const SimpleModeChangePinScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The two rows that open the contact and group chat lists, shared with
/// first-time setup.
class SimpleModeListsCard extends StatelessWidget {
  const SimpleModeListsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final connector = context.watch<MeshCoreConnector>();
    final service = context.watch<SimpleModeService>();
    final hasRadio = service.hasRadio;
    void push(Widget page) => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => page));
    return MeshCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          MeshNavTile(
            icon: Icons.person_outline,
            title: l10n.simpleMode_contactsRow(
              service.allowedContacts(connector).length,
            ),
            subtitle: hasRadio
                ? l10n.simpleMode_contactsRowSubtitle
                : l10n.simpleMode_noRadio,
            onTap: hasRadio
                ? () => push(const SimpleModeContactsScreen())
                : null,
          ),
          const Divider(height: 1, indent: 16),
          MeshNavTile(
            icon: Icons.groups_outlined,
            title: l10n.simpleMode_channelsRow(
              service.allowedChannels(connector).length,
            ),
            subtitle: hasRadio
                ? l10n.simpleMode_channelsRowSubtitle
                : l10n.simpleMode_noRadio,
            onTap: hasRadio
                ? () => push(const SimpleModeChannelsScreen())
                : null,
          ),
        ],
      ),
    );
  }
}
