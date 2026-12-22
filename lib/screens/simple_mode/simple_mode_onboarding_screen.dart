import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../connector/meshcore_connector.dart';
import '../../l10n/l10n.dart';
import '../../services/remote_radio/start_choice.dart';
import '../../services/simple_mode_service.dart';
import '../../widgets/adaptive_app_bar_title.dart';
import '../../widgets/mesh_ui.dart';
import '../connect_screen.dart';
import '../remote_radio_screen.dart';
import '../simple_mode_setup_screen.dart';

/// First-time setup on a new install, for the adult: connect the radio,
/// pick who Simple Mode shows, then start Simple Mode. "Use Advanced Mode"
/// skips it and opens the app as before.
///
/// The step lives in [SimpleModeService.setupStep], because connecting a
/// radio replaces every route and this page is built again afterwards.
class SimpleModeOnboardingScreen extends StatelessWidget {
  const SimpleModeOnboardingScreen({super.key});

  static const int _welcome = 0;
  static const int _connect = 1;
  static const int _choose = 2;
  static const int _ready = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final connector = context.watch<MeshCoreConnector>();
    final service = context.watch<SimpleModeService>();
    final step = service.setupStep.clamp(_welcome, _ready);
    final radioReady = connector.isConnected && service.hasRadio;

    void go(int value) => service.setSetupStep(value);

    final String title;
    final List<Widget> body;
    final Widget button;
    switch (step) {
      case _welcome:
        title = l10n.simpleMode_welcomeTitle;
        body = [
          _Paragraph(l10n.simpleMode_welcomeText),
          _Paragraph(l10n.simpleMode_welcomeText2),
          const SizedBox(height: 16),
          Center(
            child: TextButton(
              onPressed: () => service.completeSetup(simple: false),
              child: Text(l10n.simpleMode_useAdvanced),
            ),
          ),
        ];
        button = FilledButton(
          onPressed: () => go(_connect),
          child: Text(l10n.simpleMode_setupStart),
        );
      case _connect:
        title = l10n.simpleMode_setupConnectTitle;
        final name = connector.selfName ?? connector.lastRadioName ?? '';
        body = [
          _Paragraph(l10n.simpleMode_setupConnectText),
          if (radioReady)
            MeshInfoCard(l10n.simpleMode_setupConnected(name))
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: OutlinedButton.icon(
                icon: const Icon(Icons.bluetooth_searching),
                label: Text(l10n.simpleMode_setupConnect),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => StartChoice.load() == StartChoice.remote
                        ? const RemoteRadioScreen()
                        : const ConnectScreen(),
                  ),
                ),
              ),
            ),
        ];
        button = FilledButton(
          onPressed: radioReady ? () => go(_choose) : null,
          child: Text(l10n.common_continue),
        );
      case _choose:
        title = l10n.simpleMode_setupChooseTitle;
        body = [
          _Paragraph(l10n.simpleMode_setupChooseText),
          const SizedBox(height: 8),
          const SimpleModeListsCard(),
        ];
        button = FilledButton(
          onPressed: () => go(_ready),
          child: Text(l10n.common_continue),
        );
      default:
        title = l10n.simpleMode_setupDoneTitle;
        body = [
          MeshInfoCard(simpleModeSummary(l10n, service, connector)),
          _Paragraph(l10n.simpleMode_setupPinNote),
        ];
        button = FilledButton(
          onPressed: () => service.completeSetup(simple: true),
          child: Text(l10n.simpleMode_setupFinish),
        );
    }

    return PopScope(
      canPop: step == _welcome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && step > _welcome) go(step - 1);
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          automaticallyImplyLeading: false,
          leading: step > _welcome
              ? IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => go(step - 1),
                )
              : null,
          title: AdaptiveAppBarTitle(title),
        ),
        body: ListView(
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          children: [
            if (step > _welcome)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(
                  l10n.simpleMode_stepOf(step, _ready),
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ...body,
          ],
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: button,
        ),
      ),
    );
  }
}

class _Paragraph extends StatelessWidget {
  final String text;

  const _Paragraph(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
    );
  }
}
