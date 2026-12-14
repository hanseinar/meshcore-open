import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/services/update_check_service.dart';
import 'package:meshcore_open/theme/mesh_theme.dart';
import 'package:meshcore_open/widgets/update_check_sheet.dart';

final _page = Uri.https(
  'github.com',
  '/hanseinar/meshcore-open/releases/tag/la8dka-latest',
);
final _release = UpdateRelease('la8dka-latest', _page);

final _shotKey = GlobalKey();

Future<void> _shot(WidgetTester tester, String name) async {
  final dir = Platform.environment['LA8DKA_SHOTS'];
  if (dir == null || dir.isEmpty) return;
  final boundary =
      _shotKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    await Directory(dir).create(recursive: true);
    await File('$dir/$name.png').writeAsBytes(data!.buffer.asUint8List());
  });
}

void main() {
  group('build numbers', () {
    test('installed run comes from the build number', () {
      expect(runFromBuildNumber('1212'), 212);
      expect(runFromBuildNumber('1'), isNull);
      expect(runFromBuildNumber('1000'), isNull);
      expect(runFromBuildNumber(''), isNull);
    });

    test('published run comes from the release title', () {
      expect(runFromReleaseTitle('MeshCore Open LA8DKA, build 212'), 212);
      expect(
        runFromReleaseTitle('MeshCore Open LA8DKA for Windows, build 9'),
        9,
      );
      expect(runFromReleaseTitle('Something else'), isNull);
    });

    test('compare', () {
      UpdateState s(int? installed, int latest) => compareBuilds(
        installedRun: installed,
        latestRun: latest,
        publishedAt: null,
        page: _page,
      ).state;
      expect(s(212, 212), UpdateState.upToDate);
      expect(s(213, 212), UpdateState.upToDate);
      expect(s(210, 212), UpdateState.newer);
      expect(s(null, 212), UpdateState.localBuild);
    });
  });

  group('checkForUpdate', () {
    test('reads the release and compares', () async {
      late Uri asked;
      final client = MockClient((request) async {
        asked = request.url;
        return http.Response(
          jsonEncode({
            'name': 'MeshCore Open LA8DKA, build 215',
            'published_at': '2026-12-14T06:00:00Z',
          }),
          200,
        );
      });
      final result = await checkForUpdate(
        _release,
        client: client,
        buildNumber: () async => '1212',
      );
      expect(
        asked.toString(),
        'https://api.github.com/repos/hanseinar/meshcore-open/releases/tags/la8dka-latest',
      );
      expect(result.state, UpdateState.newer);
      expect(result.installedRun, 212);
      expect(result.latestRun, 215);
      expect(result.publishedAt, DateTime.utc(2026, 12, 14, 6).toLocal());
    });

    test('fails on an HTTP error', () async {
      final client = MockClient((_) async => http.Response('nope', 404));
      await expectLater(
        checkForUpdate(
          _release,
          client: client,
          buildNumber: () async => '1212',
        ),
        throwsA(isA<UpdateCheckException>()),
      );
    });
  });

  group('sheet', () {
    late AppLocalizations l10n;

    setUpAll(() async {
      l10n = await AppLocalizations.delegate.load(const Locale('en'));
    });

    Future<void> pumpSheet(
      WidgetTester tester,
      Future<UpdateCheckResult> Function() check,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.7;
      addTearDown(tester.view.reset);
      await tester.runAsync(() async {
        await (FontLoader(
          MeshFonts.sans,
        )..addFont(rootBundle.load('assets/fonts/Inter.ttf'))).load();
      });
      late BuildContext host;
      await tester.pumpWidget(
        RepaintBoundary(
          key: _shotKey,
          child: MaterialApp(
            theme: MeshTheme.light(),
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) {
                host = context;
                return const Scaffold(body: SizedBox.expand());
              },
            ),
          ),
        ),
      );
      showUpdateCheckSheet(host, _release, check: check);
      await tester.pumpAndSettle();
    }

    testWidgets('new version: says so and offers Download', (tester) async {
      await pumpSheet(
        tester,
        () async => compareBuilds(
          installedRun: 212,
          latestRun: 215,
          publishedAt: DateTime(2026, 12, 14, 6, 41),
          page: _page,
        ),
      );
      expect(find.text(l10n.update_newerTitle), findsOneWidget);
      expect(
        find.text(l10n.update_newerBody('215', '14.12.2026 06:41', '212')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('update_download')), findsOneWidget);
      await _shot(tester, 'update-newer');
    });

    testWidgets('up to date: no download', (tester) async {
      await pumpSheet(
        tester,
        () async => compareBuilds(
          installedRun: 215,
          latestRun: 215,
          publishedAt: null,
          page: _page,
        ),
      );
      expect(find.text(l10n.update_upToDateTitle), findsOneWidget);
      expect(find.byKey(const ValueKey('update_download')), findsNothing);
      await _shot(tester, 'update-ok');
    });

    testWidgets('no answer: try again', (tester) async {
      var calls = 0;
      await pumpSheet(tester, () async {
        calls++;
        throw const UpdateCheckException('offline');
      });
      expect(find.text(l10n.update_failedTitle), findsOneWidget);
      await tester.tap(find.text(l10n.update_tryAgain));
      await tester.pumpAndSettle();
      expect(calls, 2);
    });
  });
}
