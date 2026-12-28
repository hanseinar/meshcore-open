import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/models/contact.dart';
import 'package:meshcore_open/screens/map_screen.dart';
import 'package:meshcore_open/services/app_settings_service.dart';
import 'package:meshcore_open/services/live_packets/live_packet_feed.dart';
import 'package:meshcore_open/services/live_packets/live_route.dart';
import 'package:meshcore_open/services/live_packets/live_socket.dart';
import 'package:meshcore_open/services/map_tile_cache_service.dart';
import 'package:meshcore_open/services/path_history_service.dart';
import 'package:meshcore_open/services/storage_service.dart';
import 'package:meshcore_open/services/ui_view_state_service.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:meshcore_open/theme/mesh_theme.dart';
import 'package:meshcore_open/widgets/live_packet_layer.dart';
import 'package:meshcore_open/widgets/network_map_online_layer.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Connector extends MeshCoreConnector {
  final frames = StreamController<Uint8List>.broadcast();
  List<Contact> nodes = [];

  @override
  Stream<Uint8List> get receivedFrames => frames.stream;

  @override
  bool get isConnected => true;

  @override
  double? get selfLatitude => 59.2;

  @override
  double? get selfLongitude => 6.2;

  @override
  List<Contact> get allContacts => List.unmodifiable(nodes);

  @override
  List<Contact> get contacts => List.unmodifiable(nodes);

  @override
  Future<void> getChannels({int? maxChannels, bool force = false}) async {}
}

class _NoCache implements BaseCacheManager {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoTiles extends MapTileCacheService {
  _NoTiles(AppSettingsService settings)
    : super(appSettingsService: settings, cacheManager: _NoCache());

  @override
  Widget buildTileLayer(BuildContext context, {double opacity = 1}) => Stack(
    fit: StackFit.expand,
    children: [
      TileLayer(urlTemplate: source.urlTemplate, maxNativeZoom: 16, tileProvider: NetworkTileProvider(cachingProvider: const DisabledMapCachingProvider())),
      TileLayer(urlTemplate: source.labelsUrlTemplate, maxNativeZoom: 16, tileProvider: NetworkTileProvider(cachingProvider: const DisabledMapCachingProvider())),
    ],
  );
}

Contact _node(List<int> key, String name, double lat, double lon, {bool heard = true}) => Contact(
  publicKey: Uint8List.fromList([...key, ...List.filled(30, 1)]),
  name: name, type: advTypeRepeater, pathLength: 0, path: Uint8List(0),
  latitude: lat, longitude: lon,
  lastSeen: heard ? DateTime.now() : DateTime.fromMillisecondsSinceEpoch(0),
);

final _shotKey = GlobalKey();

/// Loads every font the app ships (Inter, JetBrains Mono, Material icons and
/// the rest of FontManifest.json), so text and icons draw as in the app.
Future<void> _loadFonts(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final family in ['FlutterTest', 'Ahem', 'Roboto']) {
      final m = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List<dynamic>;
      final inter = m.cast<Map<String, dynamic>>().firstWhere((e) => '${e['family']}'.contains('Inter'));
      final l = FontLoader(family);
      for (final f in (inter['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        l.addFont(rootBundle.load(f['asset'] as String));
      }
      await l.load();
    }
    final manifest =
        jsonDecode(await rootBundle.loadString('FontManifest.json'))
            as List<dynamic>;
    for (final entry in manifest.cast<Map<String, dynamic>>()) {
      final loader = FontLoader(entry['family'] as String);
      final fonts = (entry['fonts'] as List<dynamic>)
          .cast<Map<String, dynamic>>();
      for (final font in fonts) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
  });
}

/// Saves a picture of the screen when LA8DKA_SHOTS names a folder.
Future<void> _shot(WidgetTester tester, String name) async {
  final dir = Platform.environment['LA8DKA_SHOTS'];
  if (dir == null || dir.isEmpty) return;
  final boundary =
      _shotKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(
      pixelRatio: tester.view.devicePixelRatio,
    );
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    await Directory(dir).create(recursive: true);
    await File('$dir/$name.png').writeAsBytes(data!.buffer.asUint8List());
  });
}


void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  late _Connector connector;
  late AppSettingsService settings;

  Future<void> openMap(WidgetTester tester, {Size? size}) async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    tester.view.physicalSize = size ?? const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    connector = _Connector();
    settings = AppSettingsService();
    final tiles = _NoTiles(settings);
    final paths = PathHistoryService(StorageService());
    final viewState = UiViewStateService();
    addTearDown(() {
      connector.dispose();
      tiles.dispose();
      settings.dispose();
      paths.dispose();
      viewState.dispose();
    });
    await tester.pumpWidget(
      RepaintBoundary(key: _shotKey, child: MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(value: connector),
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(value: paths),
          ChangeNotifierProvider.value(value: viewState),
          ChangeNotifierProvider<MapTileCacheService>.value(value: tiles),
        ],
        child: MaterialApp(
          theme: MeshTheme.dark(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          debugShowCheckedModeBanner: false,
          home: const MapScreen(hideBackButton: true),
        ),
      )),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump();
  }

  Future<void> real(WidgetTester tester, int rounds) async {
    for (var i = 0; i < rounds; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
      await tester.pump(const Duration(milliseconds: 150));
    }
  }

  testWidgets('pictures', (tester) async {
    HttpOverrides.global = null;
    await _loadFonts(tester);
    await openMap(tester);
    connector.nodes = [
      _node([0xDA, 0x4D], 'Eksempel A', 59.35, 6.1),
      _node([0x1D, 0xFB], 'Eksempel B', 59.22, 6.17),
      _node([0x11, 0x22], 'Eksempel C', 59.03, 6.05),
      for (var i = 0; i < 9; i++)
        _node([0x30 + i, 0x10], 'Eksempel ${i + 4}', 59.0 + (i * 37 % 23) * 0.016, 5.95 + (i * 53 % 29) * 0.018),
      Contact(publicKey: Uint8List.fromList(List.filled(32, 0x77)), name: 'Kari', type: advTypeChat, pathLength: 0, path: Uint8List(0), latitude: 59.17, longitude: 6.27, lastSeen: DateTime.now()),
      Contact(publicKey: Uint8List.fromList(List.filled(32, 0x78)), name: 'Room', type: advTypeRoom, pathLength: 0, path: Uint8List(0), latitude: 59.12, longitude: 6.13, lastSeen: DateTime.now()),
    ];
    connector.notifyListeners();
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byIcon(Icons.remove));
      await tester.pump(const Duration(milliseconds: 600));
    }
    await real(tester, 25);
    await _shot(tester, '1-radio');
    await tester.tap(find.byTooltip(l10n.map_livePackets));
    await tester.pump(const Duration(milliseconds: 100));
    connector.frames.add(Uint8List.fromList([0x88, 40, 200, 0x15, 0x43, 0x11, 0x22, 0xDA, 0x4D, 0x1D, 0xFB, 1, 2, 3]));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    await tester.pump(const Duration(milliseconds: 700));
    await _shot(tester, '2-radio-live');
    await tester.tap(find.byIcon(Icons.layers));
    await real(tester, 60);
    await _shot(tester, '3-both-live');
    await tester.tap(find.byTooltip(l10n.map_showOnlineLinks));
    await real(tester, 70);
    await _shot(tester, '4-both-links');
    await tester.tap(find.byIcon(Icons.radio).first);
    await real(tester, 4);
    await tester.tap(find.byTooltip(l10n.map_zoomIn));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.byTooltip(l10n.map_zoomIn));
    await real(tester, 25);
    await tester.longPress(find.byType(MapNodeDot).first);
    await real(tester, 5);
    await _shot(tester, '7-valgt');
    await tester.tap(find.byTooltip(l10n.common_close));
    await tester.tap(find.byIcon(Icons.layers));
    await real(tester, 15);
    final ring = find.byType(InternetNodeRing);
    // One in the open part of the map, clear of the panels.
    final open = [
      for (var i = 0; i < ring.evaluate().length; i++) tester.getCenter(ring.at(i)),
    ].where((p) => const Rect.fromLTRB(90, 240, 380, 420).contains(p)).toList();
    if (open.isNotEmpty) {
      await tester.tapAt(open.first);
      await real(tester, 8);
      await _shot(tester, '6-internet-node');
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 90));
  }, timeout: const Timeout(Duration(minutes: 10)));
}
