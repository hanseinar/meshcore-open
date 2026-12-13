import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/models/contact.dart';
import 'package:meshcore_open/screens/repeater_timing_screen.dart';
import 'package:meshcore_open/services/repeater_timing_tuner.dart';
import 'package:meshcore_open/theme/mesh_theme.dart';
import 'package:provider/provider.dart';

class _ConnectedConnector extends MeshCoreConnector {
  @override
  bool get isConnected => true;
}

TuneNeighbour _n(int id, double snr, int heard) => TuneNeighbour(
  prefix: Uint8List.fromList([0xA0 + id, 0x1B, 0x2C, 0x3D]),
  lastHeardSecs: heard,
  snr: snr,
);

/// A repeater four hops away that answers every request after 3 s.
class _SlowLink implements RepeaterTuneLink {
  _SlowLink({bool alreadyRight = false})
    : values = alreadyRight
          ? {'txdelay': '1.4', 'direct.txdelay': '0.7', 'rxdelay': '3'}
          : {'txdelay': '0.5', 'direct.txdelay': '0.3', 'rxdelay': '0'};

  final Map<String, String> values;
  final List<String> sent = [];
  final table = [
    _n(1, 9.5, 1800),
    _n(2, 6.25, 7200),
    _n(3, 3.0, 40000),
    _n(4, 1.5, 90000),
    _n(5, 0.75, 200000),
    _n(6, -2.5, 3000),
    _n(7, 4.0, 500000),
  ];

  static const _reply = Duration(seconds: 3);

  @override
  int get hops => 4;

  @override
  int timeoutMs({required bool flood}) => flood ? 14000 : 11000;

  @override
  Future<String> cli(String command, {required bool flood}) async {
    sent.add(command);
    await Future<void>.delayed(_reply);
    final parts = command.split(' ');
    if (parts.first == 'set') {
      values[parts[1]] = parts[2];
      return 'OK';
    }
    if (parts.first == 'get') return '> ${values[parts[1]]}';
    return 'OK';
  }

  @override
  Future<NeighbourPage> neighbours(int offset, {required bool flood}) async {
    sent.add('neighbours $offset');
    await Future<void>.delayed(_reply);
    return NeighbourPage(table.length, table.sublist(offset));
  }

  @override
  Future<int> uptimeSecs({required bool flood}) async {
    sent.add('status');
    await Future<void>.delayed(_reply);
    return 30 * 3600;
  }
}

final _repeater = Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => i + 1)),
  name: 'NO-4130 Prestagarden',
  type: advTypeRepeater,
  pathLength: 4,
  path: Uint8List.fromList([1, 2, 3, 4]),
  lastSeen: DateTime.fromMillisecondsSinceEpoch(0),
);

final _shotKey = GlobalKey();

/// Saves a picture of the screen when LA8DKA_SHOTS names a folder.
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

final _navigatorKey = GlobalKey<NavigatorState>();

void main() {
  late AppLocalizations l10n;
  late DateTime now;
  late _SlowLink link;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  Future<void> loadFonts(WidgetTester tester) async {
    await tester.runAsync(() async {
      await (FontLoader(
        MeshFonts.sans,
      )..addFont(rootBundle.load('assets/fonts/Inter.ttf'))).load();
      await (FontLoader(
        MeshFonts.mono,
      )..addFont(rootBundle.load('assets/fonts/JetBrainsMono.ttf'))).load();
    });
  }

  Future<void> pumpScreen(
    WidgetTester tester, {
    bool alreadyRight = false,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.7;
    addTearDown(tester.view.reset);
    now = DateTime(2026, 12, 13, 12);
    link = _SlowLink(alreadyRight: alreadyRight);
    await tester.pumpWidget(
      RepaintBoundary(
        key: _shotKey,
        child: ChangeNotifierProvider<MeshCoreConnector>(
          create: (_) => _ConnectedConnector(),
          child: MaterialApp(
            navigatorKey: _navigatorKey,
            theme: MeshTheme.light(),
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: Center(child: Text('home'))),
          ),
        ),
      ),
    );
    _navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => RepeaterTimingScreen(
          repeater: _repeater,
          linkFactory: (_, _) => link,
          now: () => now,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.scrollUntilVisible(
      find.text(text),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text(text));
    await tester.pump();
  }

  /// Moves the fake clock and the test clock together, a second at a time.
  Future<void> advance(WidgetTester tester, int seconds) async {
    for (var i = 0; i < seconds; i++) {
      now = now.add(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
    }
  }

  testWidgets('starts with one short text and one button', (tester) async {
    await loadFonts(tester);
    await pumpScreen(tester);
    expect(find.text(l10n.timingTune_intro), findsOneWidget);
    expect(find.text(l10n.timingTune_start), findsOneWidget);
    await _shot(tester, 'tune-1-ready');
  });

  testWidgets('recommends, applies on confirm and says done', (tester) async {
    await loadFonts(tester);
    await pumpScreen(tester);
    await tapText(tester, l10n.timingTune_start);

    await advance(tester, 14);
    expect(find.text(l10n.timingTune_stepDiscover), findsOneWidget);
    expect(find.textContaining('About '), findsOneWidget);
    await _shot(tester, 'tune-2-working');

    await advance(tester, 120);
    expect(find.text(l10n.timingTune_changeTitle), findsOneWidget);
    expect(find.text('1.4'), findsOneWidget);
    expect(link.sent.where((c) => c.startsWith('set ')), isEmpty);
    await _shot(tester, 'tune-3-recommend');

    await tapText(tester, l10n.timingTune_apply);
    await advance(tester, 20);
    expect(link.sent.where((c) => c.startsWith('set ')), [
      'set txdelay 1.4',
      'set direct.txdelay 0.7',
      'set rxdelay 3',
    ]);
    expect(find.text(l10n.timingTune_doneTitle), findsOneWidget);
    await _shot(tester, 'tune-4-done');

    await tapText(tester, l10n.timingTune_close);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('says all OK when nothing needs changing', (tester) async {
    await loadFonts(tester);
    await pumpScreen(tester, alreadyRight: true);
    await tapText(tester, l10n.timingTune_start);
    await advance(tester, 140);
    expect(find.text(l10n.timingTune_okTitle), findsOneWidget);
    expect(find.text(l10n.timingTune_apply), findsNothing);
    expect(find.text(l10n.timingTune_close), findsOneWidget);
    await _shot(tester, 'tune-5-ok');
    await tester.tap(find.text(l10n.timingTune_neighboursCount('5', '7')));
    await tester.pump(const Duration(seconds: 1));
    await _shot(tester, 'tune-6-neighbours');
  });

  testWidgets('stop ends the run without changes', (tester) async {
    await pumpScreen(tester);
    await tapText(tester, l10n.timingTune_start);
    await advance(tester, 4);
    await tapText(tester, l10n.timingTune_stop);
    await advance(tester, 4);
    expect(find.text(l10n.timingTune_stopped), findsOneWidget);
    expect(link.sent, isNot(contains('discover.neighbors')));
    expect(find.text(l10n.timingTune_tryAgain), findsOneWidget);
  });
}
