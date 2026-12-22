import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../services/remote_radio/start_choice.dart';
import '../services/simple_mode_service.dart';
import 'channels_screen.dart';
import 'connect_screen.dart';
import 'remote_radio_screen.dart';
import 'share_radio_screen.dart';
import 'simple_mode/simple_home_screen.dart';
import 'simple_mode/simple_mode_onboarding_screen.dart';
import 'start_choice_screen.dart';

/// The app's first route. Picks first-time setup, the Simple Mode start
/// screen or the main screens of Advanced Mode, and follows mode changes.
class MainHome extends StatelessWidget {
  const MainHome({super.key});

  @override
  Widget build(BuildContext context) {
    (bool, bool)? mode;
    try {
      mode = context.select<SimpleModeService, (bool, bool)>(
        (service) => (service.needsSetup, service.isSimple),
      );
    } on ProviderNotFoundException {
      // Tests and tools that build the app without Simple Mode.
      mode = null;
    }
    // LA8DKA fork: a PC that shares its radio opens on that page.
    final choice = StartChoice.load();
    if (choice == StartChoice.share) return const ShareRadioScreen(home: true);
    if (mode != null) {
      final (needsSetup, isSimple) = mode;
      if (needsSetup &&
          choice == null &&
          (StartChoice.canShare || StartChoice.canUseRemote)) {
        return const StartChoiceScreen();
      }
      if (needsSetup) return const SimpleModeOnboardingScreen();
      if (isSimple) return const SimpleHomeScreen();
    }
    return context.read<MeshCoreConnector>().hasRadioData
        ? const ChannelsScreen()
        : choice == StartChoice.remote
        ? const RemoteRadioScreen(home: true)
        : const ConnectScreen();
  }
}
