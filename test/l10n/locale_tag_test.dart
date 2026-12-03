import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/l10n/locale_tag.dart';

const _supported = AppLocalizations.supportedLocales;
const _english = Locale('en');
const _norwegian = Locale('nb', 'NO');

Locale _resolve(List<Locale>? preferred) {
  return resolveAppLocale(preferred, _supported);
}

Widget _app() {
  return WidgetsApp(
    color: const Color(0xFF000000),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: _supported,
    localeListResolutionCallback: resolveAppLocale,
    builder: _emptyBuilder,
  );
}

Widget _emptyBuilder(BuildContext context, Widget? child) {
  return const SizedBox.shrink();
}

void main() {
  test('untranslated device language falls back to English', () {
    expect(_resolve(const [_norwegian]), _english);
  });

  test('no device languages falls back to English', () {
    expect(_resolve(null), _english);
    expect(_resolve(const []), _english);
  });

  test('never falls back to the first supported locale', () {
    expect(_supported.first, isNot(_english));
    expect(_resolve(const [Locale('fi', 'FI')]), _english);
  });

  test('a translated device language is used', () {
    expect(_resolve(const [Locale('sv', 'SE')]), const Locale('sv'));
  });

  test('a later translated device language is used', () {
    const preferred = [_norwegian, Locale('de', 'DE')];
    expect(_resolve(preferred), const Locale('de'));
  });

  test('a regional variant is kept', () {
    expect(_resolve(const [Locale('pt', 'PT')]), const Locale('pt', 'PT'));
  });

  testWidgets('app shows English on an untranslated device', (tester) async {
    tester.platformDispatcher.localesTestValue = const [_norwegian];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(SizedBox));
    expect(Localizations.localeOf(context), _english);
  });
}
