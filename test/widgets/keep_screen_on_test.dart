import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/services/app_settings_service.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:meshcore_open/widgets/keep_screen_on.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late List<bool> calls;
  late AppSettingsService settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    settings = AppSettingsService();
    await settings.loadSettings();
    calls = [];
    KeepScreenOn.toggle = (enable) async => calls.add(enable);
  });

  Widget app({required bool open}) => ChangeNotifierProvider.value(
    value: settings,
    child: MaterialApp(
      home: open ? const KeepScreenOn(child: Text('chat')) : const Text('list'),
    ),
  );

  testWidgets('does nothing while the setting is off', (tester) async {
    await tester.pumpWidget(app(open: true));
    await tester.pumpWidget(app(open: false));
    expect(calls, isEmpty);
  });

  testWidgets('holds the screen on while open and releases it on close', (
    tester,
  ) async {
    await settings.setKeepScreenOnInChats(true);
    await tester.pumpWidget(app(open: true));
    expect(calls, [true]);
    await tester.pump();
    expect(calls, [true], reason: 'no repeat calls on rebuild');
    await tester.pumpWidget(app(open: false));
    expect(calls, [true, false]);
  });

  testWidgets('follows the setting while the chat is open', (tester) async {
    await tester.pumpWidget(app(open: true));
    await settings.setKeepScreenOnInChats(true);
    await tester.pump();
    expect(calls, [true]);
    await settings.setKeepScreenOnInChats(false);
    await tester.pump();
    expect(calls, [true, false]);
  });

  testWidgets('a chat on top of another keeps the lock when it closes', (
    tester,
  ) async {
    await settings.setKeepScreenOnInChats(true);
    Widget stacked({required bool top}) => ChangeNotifierProvider.value(
      value: settings,
      child: MaterialApp(
        home: Column(
          children: [
            const KeepScreenOn(child: Text('channel')),
            if (top) const KeepScreenOn(child: Text('dm')),
          ],
        ),
      ),
    );
    await tester.pumpWidget(stacked(top: true));
    expect(calls, [true]);
    // The chat on top closes; the one below is still open.
    await tester.pumpWidget(stacked(top: false));
    expect(calls, [true]);
    await tester.pumpWidget(app(open: false));
    expect(calls, [true, false]);
  });

  test('the setting is saved and read back', () async {
    await settings.setKeepScreenOnInChats(true);
    final reloaded = AppSettingsService();
    await reloaded.loadSettings();
    expect(reloaded.settings.keepScreenOnInChats, isTrue);
  });
}
