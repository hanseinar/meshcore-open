import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../services/remote_radio/start_choice.dart';
import '../utils/main_navigation.dart';
import '../widgets/adaptive_app_bar_title.dart';
import '../widgets/mesh_ui.dart';

/// LA8DKA fork: the first page of a new install. A PC either shares its radio
/// with a phone or uses it itself; a phone either has the radio nearby or uses
/// the one at home.
class StartChoiceScreen extends StatelessWidget {
  const StartChoiceScreen({super.key});

  Future<void> _choose(BuildContext context, StartChoice choice) async {
    await choice.save();
    if (context.mounted) showMainHome(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pc = StartChoice.canShare;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: AdaptiveAppBarTitle(l10n.simpleMode_welcomeTitle),
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Text(
                    pc ? l10n.startChoice_titlePc : l10n.startChoice_titlePhone,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                _Choice(
                  key: const ValueKey('start_choice_local'),
                  icon: pc ? Icons.computer : Icons.bluetooth,
                  title: pc
                      ? l10n.startChoice_localPc
                      : l10n.startChoice_localPhone,
                  text: pc
                      ? l10n.startChoice_localPcText
                      : l10n.startChoice_localPhoneText,
                  onTap: () => _choose(context, StartChoice.local),
                ),
                _Choice(
                  key: const ValueKey('start_choice_remote'),
                  icon: pc ? Icons.cell_tower : Icons.home_outlined,
                  title: pc ? l10n.startChoice_share : l10n.startChoice_remote,
                  text: pc
                      ? l10n.startChoice_shareText
                      : l10n.startChoice_remoteText,
                  onTap: () => _choose(
                    context,
                    pc ? StartChoice.share : StartChoice.remote,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Text(
                    l10n.startChoice_changeLater,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MeshCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(20),
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 36, color: theme.colorScheme.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(text, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}
