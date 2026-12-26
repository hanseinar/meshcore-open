// TEMPORARY, not merged: the real app on an Android emulator. A script outside
// (android_backup_driver.py) presses the buttons in Android's own dialogs.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/main.dart' as app;
import 'package:meshcore_open/screens/backup_create_screen.dart';
import 'package:meshcore_open/screens/backup_restore_screen.dart';
import 'package:meshcore_open/services/simple_mode_service.dart';
import 'package:meshcore_open/utils/file_save.dart';
import 'package:meshcore_open/utils/main_navigation.dart';
import 'package:provider/provider.dart';

Future<void> _settle(WidgetTester tester, int seconds) async {
  final end = DateTime.now().add(Duration(seconds: seconds));
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _until(
  WidgetTester tester,
  bool Function() done, {
  int seconds = 90,
}) async {
  final end = DateTime.now().add(Duration(seconds: seconds));
  while (!done() && DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void _mark(String text) => debugPrint('MARK $text');

String _texts(Finder root) => find
    .descendant(of: root, matching: find.byType(Text))
    .evaluate()
    .map((e) => (e.widget as Text).data)
    .join(' | ');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('backup through the Android save dialog', (tester) async {
    app.main();
    await _settle(tester, 12);
    NavigatorState navigator() =>
        tester.state<NavigatorState>(find.byType(Navigator).first);
    final local = find.byKey(const ValueKey('start_choice_local'));
    if (local.evaluate().isNotEmpty) {
      await tester.tap(local);
      await _settle(tester, 2);
    }
    await Provider.of<SimpleModeService>(
      navigator().context,
      listen: false,
    ).completeSetup(simple: false);
    await _settle(tester, 2);
    final connector = Provider.of<MeshCoreConnector>(
      navigator().context,
      listen: false,
    );
    await connector.connectReview();
    navigateToMainAfterConnect(navigator().context);
    await _settle(tester, 8);

    navigator().push(
      MaterialPageRoute<void>(builder: (_) => const BackupCreateScreen()),
    );
    await _settle(tester, 2);
    final create = find.byWidgetPredicate((w) => w is FilledButton);
    final dialog = find.byType(AlertDialog);

    for (final step in ['save1', 'save2']) {
      _mark(step);
      await tester.tap(create.last);
      await _until(tester, () => dialog.evaluate().isNotEmpty);
      expect(dialog, findsOneWidget, reason: step);
      await _settle(tester, 1);
      _mark('$step-dialog ${_texts(dialog)}');
      await _settle(tester, 8);
      await tester.tap(
        find.descendant(
          of: dialog,
          matching: find.byWidgetPredicate((w) => w is FilledButton),
        ),
      );
      await _settle(tester, 1);
      expect(dialog, findsNothing);
    }

    _mark('cancel');
    await tester.tap(create.last);
    await _settle(tester, 15);
    expect(dialog, findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    expect(tester.widget<FilledButton>(create.last).onPressed, isNotNull);

    // A shorter text over a longer file: nothing of the old may be left.
    for (final (step, text) in [
      ('over1', 'x' * 200000),
      ('over2', jsonEncode({'ok': true})),
    ]) {
      _mark(step);
      final saved = await saveTextDocument(
        text,
        fileName: 'overwrite.json',
        mimeType: 'application/json',
      );
      _mark('$step-result $saved');
      expect(saved, isNotNull);
      await _settle(tester, 1);
    }

    navigator().pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const BackupRestoreScreen()),
    );
    await _settle(tester, 2);
    _mark('open');
    await tester.tap(find.byIcon(Icons.file_open_outlined));
    final rows = find.byType(CheckboxListTile);
    await _until(tester, () => rows.evaluate().isNotEmpty);
    expect(rows, findsWidgets);
    _mark('opened ${rows.evaluate().length} rows');
    await _settle(tester, 6);
    _mark('finished');
  });
}
