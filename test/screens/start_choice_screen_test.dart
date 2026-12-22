import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/screens/connect_screen.dart';
import 'package:meshcore_open/screens/main_home.dart';
import 'package:meshcore_open/screens/remote_radio_screen.dart';
import 'package:meshcore_open/screens/share_radio_screen.dart';
import 'package:meshcore_open/screens/simple_mode/simple_mode_onboarding_screen.dart';
import 'package:meshcore_open/screens/start_choice_screen.dart';
import 'package:meshcore_open/services/app_settings_service.dart';
import 'package:meshcore_open/services/remote_radio/start_choice.dart';
import 'package:meshcore_open/services/simple_mode_service.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:meshcore_open/utils/platform_info.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Connector extends MeshCoreConnector {
  @override
  Future<List<String>> listUsbPorts() async => [];
}

/// The app's first page. The tests run on Linux, which counts as a PC.
Future<void> _open(WidgetTester tester, {bool existingInstall = false}) async {
  final simple = SimpleModeService()..load(existingInstall: existingInstall);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<MeshCoreConnector>(create: (_) => _Connector()),
        ChangeNotifierProvider(create: (_) => AppSettingsService()),
        ChangeNotifierProvider.value(value: simple),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MainHome(),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.scrollUntilVisible(
    find.byKey(ValueKey(key)),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(find.byKey(ValueKey(key)));
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });

  testWidgets('a PC that shares opens there, and can go back', (tester) async {
    await _open(tester);
    expect(find.byType(StartChoiceScreen), findsOneWidget);
    await _tap(tester, 'start_choice_remote');
    expect(find.byType(ShareRadioScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    await _open(tester);
    expect(find.byType(ShareRadioScreen), findsOneWidget);
    await _tap(tester, 'share_radio_use_here');
    expect(find.byType(SimpleModeOnboardingScreen), findsOneWidget);
    expect(StartChoice.load(), StartChoice.local);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a radio on this PC goes on with first-time setup', (
    tester,
  ) async {
    await _open(tester);
    await _tap(tester, 'start_choice_local');
    expect(find.byType(SimpleModeOnboardingScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a phone with its radio at home gets that page after setup', (
    tester,
  ) async {
    PlatformInfo.debugIsAndroidOverride = true;
    addTearDown(() => PlatformInfo.debugIsAndroidOverride = null);
    await _open(tester);
    await _tap(tester, 'start_choice_remote');
    expect(find.byType(SimpleModeOnboardingScreen), findsOneWidget);
    await tester.tap(find.text('Use Advanced Mode'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(RemoteRadioScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('an existing install is not asked', (tester) async {
    await _open(tester, existingInstall: true);
    expect(find.byType(StartChoiceScreen), findsNothing);
    expect(find.byType(ConnectScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
