import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/models/app_settings.dart';
import 'package:meshcore_open/screens/quick_messages_screen.dart';
import 'package:meshcore_open/services/app_settings_service.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:meshcore_open/widgets/quick_message_sheet.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppSettingsService settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    settings = AppSettingsService();
    await settings.loadSettings();
  });

  Widget app(Widget home) => ChangeNotifierProvider.value(
    value: settings,
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );

  group('storage', () {
    test('quick messages round-trip and ignore non-text entries', () {
      final json = AppSettings(quickMessages: ['QRV', 'On my way']).toJson();
      expect(json['quick_messages'], ['QRV', 'On my way']);
      expect(AppSettings.fromJson(json).quickMessages, ['QRV', 'On my way']);
      expect(
        AppSettings.fromJson({
          'quick_messages': ['ok', 5, null],
        }).quickMessages,
        ['ok'],
      );
      expect(AppSettings.fromJson({}).quickMessages, isEmpty);
    });

    test('saving trims texts and drops blank ones', () async {
      await settings.setQuickMessages([' QRV ', '', '   ', 'Home']);
      expect(settings.settings.quickMessages, ['QRV', 'Home']);
    });
  });

  testWidgets('the page adds, edits and removes with undo', (tester) async {
    await tester.pumpWidget(app(const QuickMessagesScreen()));
    expect(find.text('No quick messages yet'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('quick_messages_add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'On my way');
    await tester.pump();
    // Saved once typing pauses, not on every key.
    expect(settings.settings.quickMessages, isEmpty);
    await tester.pump(const Duration(milliseconds: 700));
    expect(settings.settings.quickMessages, ['On my way']);

    await tester.tap(find.byTooltip('Remove'));
    await tester.pumpAndSettle();
    expect(settings.settings.quickMessages, isEmpty);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(settings.settings.quickMessages, ['On my way']);
  });

  testWidgets('text typed just before the page closes is saved', (
    tester,
  ) async {
    await tester.pumpWidget(app(const QuickMessagesScreen()));
    await tester.tap(find.byKey(const ValueKey('quick_messages_add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'QRV');
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(settings.settings.quickMessages, ['QRV']);
  });

  testWidgets('the sheet puts the chosen text in the message field', (
    tester,
  ) async {
    await settings.setQuickMessages(['QRV', 'On my way']);
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showQuickMessageSheet(context, controller),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('On my way'));
    await tester.pumpAndSettle();
    expect(controller.text, 'On my way');
    expect(controller.selection.baseOffset, 'On my way'.length);
  });

  testWidgets('the sheet opens the page from "Edit quick messages"', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () =>
                  showQuickMessageSheet(context, TextEditingController()),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('quick_messages_edit')));
    await tester.pumpAndSettle();
    expect(find.byType(QuickMessagesScreen), findsOneWidget);
  });
}
