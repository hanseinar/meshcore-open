// LA8DKA fork: runs the real app on a desktop runner (Windows in CI),
// connects the built-in review-mode radio and saves a PNG of each main
// screen, so the desktop build can be looked at before anyone installs it.
//
//   flutter test integration_test/screenshots_test.dart -d windows
//
// PNGs go to LA8DKA_SCREENSHOT_DIR (default: build/screenshots). Flutter
// errors raised while a screen is shown are collected and printed instead
// of stopping the run, so one broken screen does not hide the others; the
// test fails at the end if there were any.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/main.dart' as app;
import 'package:meshcore_open/screens/antenna_coverage_screen.dart';
import 'package:meshcore_open/screens/app_settings_screen.dart';
import 'package:meshcore_open/screens/channel_chat_screen.dart';
import 'package:meshcore_open/screens/channel_participants_screen.dart';
import 'package:meshcore_open/screens/channel_wash_screen.dart';
import 'package:meshcore_open/screens/contacts_screen.dart';
import 'package:meshcore_open/screens/map_screen.dart';
import 'package:meshcore_open/screens/quick_messages_screen.dart';
import 'package:meshcore_open/screens/settings_screen.dart';
import 'package:meshcore_open/screens/simple_mode/simple_inbox_screen.dart';
import 'package:meshcore_open/screens/simple_mode/simple_pick_recipient_screen.dart';
import 'package:meshcore_open/screens/simple_mode/simple_pin_screen.dart';
import 'package:meshcore_open/screens/simple_mode/simple_settings_screen.dart';
import 'package:meshcore_open/screens/simple_mode_setup_screen.dart';
import 'package:meshcore_open/services/simple_mode_service.dart';
import 'package:meshcore_open/utils/main_navigation.dart';
import 'package:provider/provider.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('LA8DKA desktop screenshots', (tester) async {
    final outDir = Directory(
      Platform.environment['LA8DKA_SCREENSHOT_DIR'] ?? 'build/screenshots',
    )..createSync(recursive: true);
    final errors = <String>[];
    var current = 'startup';

    app.main();
    await _settle(tester, const Duration(seconds: 10));

    // The test binding installs its own handler; keep it to put back.
    final originalOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      errors.add('[$current] ${details.exceptionAsString()}');
      debugPrint('FLUTTER ERROR on $current: ${details.exceptionAsString()}');
    };

    try {
      Future<void> shot(String name) async {
        current = name;
        await tester.pump();
        final view = tester.binding.renderViews.first;
        final layer = view.debugLayer! as OffsetLayer;
        final image = await layer.toImage(view.paintBounds);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        File(
          '${outDir.path}/$name.png',
        ).writeAsBytesSync(bytes!.buffer.asUint8List());
        debugPrint('SCREENSHOT $name.png ${view.size}');
      }

      NavigatorState navigator() =>
          tester.state<NavigatorState>(find.byType(Navigator).first);

      Future<void> open(
        String name,
        Widget screen, {
        Duration wait = const Duration(seconds: 4),
        Finder? scrollTo,
      }) async {
        current = name;
        navigator().push(MaterialPageRoute<void>(builder: (_) => screen));
        await _settle(tester, wait);
        if (scrollTo != null) {
          await tester.scrollUntilVisible(
            scrollTo,
            300,
            scrollable: find.byType(Scrollable).first,
          );
          await _settle(tester, const Duration(seconds: 1));
        }
        await shot(name);
        navigator().pop();
        await _settle(tester, const Duration(seconds: 1));
      }

      // A fresh install first asks what the PC is for, then starts
      // first-time setup for Simple Mode.
      await shot('00-start-choice');
      await tester.tap(find.byKey(const ValueKey('start_choice_local')));
      await _settle(tester, const Duration(seconds: 2));
      await shot('00-simple-mode-welcome');
      final simple = Provider.of<SimpleModeService>(
        navigator().context,
        listen: false,
      );
      await simple.completeSetup(simple: false);
      await _settle(tester, const Duration(seconds: 2));
      await shot('01-connect');

      final connector = Provider.of<MeshCoreConnector>(
        navigator().context,
        listen: false,
      );
      current = 'connect review radio';
      await connector.connectReview();
      navigateToMainAfterConnect(navigator().context);
      await _settle(tester, const Duration(seconds: 8));
      await shot('02-channels');

      final channels = connector.channels;
      if (channels.isNotEmpty) {
        await open(
          '03-channel-chat',
          ChannelChatScreen(channel: channels.first),
        );
        await open(
          '04-channel-participants',
          ChannelParticipantsScreen(channel: channels.first),
        );
      } else {
        errors.add('review radio has no channels');
      }
      await open('05-contacts', const ContactsScreen());
      await open('06-settings', const SettingsScreen());
      await open('07-channel-check', const ChannelWashScreen());
      await open('08-app-settings', const AppSettingsScreen());
      if (Platform.isWindows) {
        await open(
          '08b-app-settings-windows',
          const AppSettingsScreen(),
          scrollTo: find.byKey(const ValueKey('windows_close_to_tray')),
        );
      }
      await open('09-quick-messages', const QuickMessagesScreen());
      await open(
        '10-map',
        const MapScreen(),
        wait: const Duration(seconds: 12),
      );
      await open(
        '11-antenna-coverage',
        const AntennaCoverageScreen(candidates: []),
        wait: const Duration(seconds: 12),
      );

      // Simple Mode with every review contact and channel allowed.
      await open('12-simple-mode-setup', const SimpleModeSetupScreen());
      current = 'simple mode';
      await simple.setContactsAllowed([
        for (final contact in connector.contacts)
          if (SimpleModeService.isPerson(contact)) contact.publicKeyHex,
      ], true);
      await simple.setChannelsAllowed([
        for (final channel in connector.channels)
          if (SimpleModeService.isPickableChannel(channel)) channel.storageId!,
      ], true);
      await simple.setSimple(true);
      showMainHome(navigator().context);
      await _settle(tester, const Duration(seconds: 3));
      await shot('13-simple-home');
      await open('14-simple-inbox', const SimpleInboxScreen());
      await open('15-simple-write', const SimplePickRecipientScreen());
      await open('16-simple-settings', const SimpleSettingsScreen());
      await open('17-simple-pin', const SimplePinScreen());
    } finally {
      FlutterError.onError = originalOnError;
    }

    if (errors.isNotEmpty) {
      debugPrint('FLUTTER ERRORS (${errors.length}):\n${errors.join('\n')}');
    }
    expect(errors, isEmpty);
  });
}

/// Lets real time pass while frames keep being drawn. pumpAndSettle is not
/// used: holiday themes and progress indicators animate without end.
Future<void> _settle(WidgetTester tester, Duration total) async {
  const step = Duration(milliseconds: 250);
  var waited = Duration.zero;
  while (waited < total) {
    await Future<void>.delayed(step);
    await tester.pump();
    waited += step;
  }
}
