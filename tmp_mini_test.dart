// TEMPORARY, not merged.
import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:meshcore_open/utils/file_save.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('save, cancel, overwrite, open', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Text('mini'))),
    );
    Future<SavedDocument?> save(String text) => saveTextDocument(
      text,
      fileName: 'overwrite.json',
      mimeType: 'application/json',
    );
    Future<void> pause() => Future<void>.delayed(const Duration(seconds: 2));

    final first = await save('x' * 200000);
    debugPrint('MARK over1 $first');
    expect(first, (name: 'overwrite.json', location: 'Download'));
    await pause();
    final cancelled = await save('cancelled');
    debugPrint('MARK cancel $cancelled');
    expect(cancelled, isNull);
    await pause();
    final copy = await save('{"copy": true}');
    debugPrint('MARK copy $copy');
    expect(copy, (name: 'overwrite (1).json', location: 'Download'));
    await pause();
    final text = jsonEncode({'ok': 'Gr\u00fc\u00dfe'});
    final second = await save(text);
    debugPrint('MARK over2 $second');
    expect(second, (name: 'overwrite.json', location: 'Download'));
    await pause();
    // As Restore Backup opens the file.
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'MeshCore backup',
          extensions: ['json'],
          mimeTypes: ['application/json'],
        ),
      ],
    );
    final read = utf8.decode(await file!.readAsBytes());
    debugPrint('MARK open ${file.name} ${read.length} characters');
    expect(read, text);
  });
}
