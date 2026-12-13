import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/services/app_settings_service.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:meshcore_open/theme/mesh_theme.dart';
import 'package:meshcore_open/widgets/connection_status_sheet.dart';
import 'package:meshcore_open/widgets/map_source_button.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StatusConnector extends MeshCoreConnector {
  final List<DirectRepeater> _heard = [
    DirectRepeater(
      pubkeyPrefix: const [0xA1, 0x2B],
      pathHashWidth: 2,
      snr: 9.5,
    ),
    DirectRepeater(
      pubkeyPrefix: const [0x4C, 0x07],
      pathHashWidth: 2,
      snr: -6.25,
    ),
  ];

  @override
  bool get isConnected => true;

  @override
  MeshCoreTransportType get activeTransport => MeshCoreTransportType.tcp;

  @override
  String? get activeTcpEndpoint => '192.168.0.43:5000';

  @override
  int? get batteryPercent => 87;

  @override
  int? get batteryMillivolts => 4050;

  @override
  int? get currentSf => 8;

  @override
  List<DirectRepeater> get directRepeaters => _heard;
}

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

void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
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

  Future<BuildContext> pumpHost(
    WidgetTester tester, {
    required MeshCoreConnector connector,
    required AppSettingsService settings,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.7;
    addTearDown(tester.view.reset);
    late BuildContext hostContext;
    await tester.pumpWidget(
      RepaintBoundary(
        key: _shotKey,
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider<MeshCoreConnector>.value(value: connector),
            ChangeNotifierProvider<AppSettingsService>.value(value: settings),
          ],
          child: MaterialApp(
            theme: MeshTheme.light(),
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) {
                hostContext = context;
                return const Scaffold(body: SizedBox.expand());
              },
            ),
          ),
        ),
      ),
    );
    return hostContext;
  }

  testWidgets('map types: three first, the rest under More maps', (
    tester,
  ) async {
    await loadFonts(tester);
    final settings = AppSettingsService();
    await tester.runAsync(settings.loadSettings);
    final context = await pumpHost(
      tester,
      connector: _StatusConnector(),
      settings: settings,
    );
    showMapSourceSheet(context);
    await tester.pumpAndSettle();

    expect(find.text('OpenTopoMap'), findsOneWidget);
    expect(find.text('OpenStreetMap Standard'), findsOneWidget);
    expect(find.text('Satellite (Esri World Imagery)'), findsOneWidget);
    expect(find.text(l10n.map_moreMaps), findsOneWidget);
    expect(find.text('Stamen Terrain'), findsNothing);
    await _shot(tester, 'gui-1-maps');

    await tester.tap(find.text(l10n.map_moreMaps));
    await tester.pumpAndSettle();
    expect(find.text('Stamen Terrain'), findsOneWidget);

    await tester.tap(find.text('OpenTopoMap'));
    await tester.pumpAndSettle();
    expect(settings.settings.mapRasterSourceId, 'opentopomap');
  });

  testWidgets('status sheet explains the app bar indicators', (tester) async {
    await loadFonts(tester);
    final settings = AppSettingsService();
    await tester.runAsync(settings.loadSettings);
    final connector = _StatusConnector();
    final context = await pumpHost(
      tester,
      connector: connector,
      settings: settings,
    );
    showConnectionStatusSheet(context, connector);
    await tester.pumpAndSettle();

    expect(
      find.text(l10n.connStatus_tcpTo('192.168.0.43:5000')),
      findsOneWidget,
    );
    expect(find.text('87% (4.05 V)'), findsOneWidget);
    expect(find.text('A12B'), findsOneWidget);
    expect(find.text('4C07'), findsOneWidget);
    expect(find.text('9.5 dB'), findsOneWidget);
    expect(find.text(l10n.connStatus_wifiNote), findsOneWidget);
    await _shot(tester, 'gui-2-status');
  });
}
