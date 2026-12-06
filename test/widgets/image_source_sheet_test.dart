import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/utils/platform_info.dart';
import 'package:meshcore_open/widgets/image_source_sheet.dart';

final _l10n = lookupAppLocalizations(const Locale('en'));

Future<ImageSource?> _choose(WidgetTester tester, {String? tap}) async {
  ImageSource? result;
  var done = false;
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async {
              result = await chooseImageSource(context);
              done = true;
            },
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  if (tap != null) {
    await tester.tap(find.text(tap));
    await tester.pumpAndSettle();
  }
  expect(done, isTrue);
  return result;
}

void main() {
  tearDown(() => PlatformInfo.debugIsAndroidOverride = null);

  testWidgets('on a phone the sheet offers camera and gallery', (
    tester,
  ) async {
    PlatformInfo.debugIsAndroidOverride = true;
    expect(
      await _choose(tester, tap: _l10n.chat_imageSourceCamera),
      ImageSource.camera,
    );
    expect(
      await _choose(tester, tap: _l10n.chat_imageSourceGallery),
      ImageSource.gallery,
    );
  });

  testWidgets('without a camera the gallery opens directly', (tester) async {
    PlatformInfo.debugIsAndroidOverride = false;
    expect(await _choose(tester), ImageSource.gallery);
    expect(find.text(_l10n.chat_imageSourceTitle), findsNothing);
  });
}
