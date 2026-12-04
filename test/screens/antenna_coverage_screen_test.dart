import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:latlong2/latlong.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/models/coverage_layer.dart';
import 'package:meshcore_open/screens/antenna_coverage_screen.dart';
import 'package:meshcore_open/screens/line_of_sight_map_screen.dart';
import 'package:meshcore_open/services/app_settings_service.dart';
import 'package:meshcore_open/services/coverage/antenna_coverage_service.dart';
import 'package:meshcore_open/services/map_tile_cache_service.dart';
import 'package:meshcore_open/storage/coverage_layer_store.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:meshcore_open/theme/mesh_theme.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

final AppLocalizations _l10n = lookupAppLocalizations(const Locale('en'));

/// A flat Terrarium tile at 20 m.
final Uint8List _flatTile = () {
  const value = 20 + 32768;
  final image = img.Image(width: 256, height: 256);
  image.clear(img.ColorRgb8(value >> 8, value & 0xFF, 0));
  return img.encodePng(image);
}();

class _MemoryStore extends CoverageLayerStore {
  List<CoverageLayer> layers;
  int saves = 0;

  _MemoryStore([this.layers = const []]);

  @override
  List<CoverageLayer> load() => [...layers];

  @override
  Future<void> save(List<CoverageLayer> layers) async {
    this.layers = [...layers];
    saves++;
  }
}

const _site = CoverageLayer(
  id: 'site-1',
  name: 'Mountain',
  latitude: 59.2,
  longitude: 6.05,
  colorValue: 0xFF2563EB,
  radiusMeters: 5000,
);

Future<AppSettingsService> _pumpScreen(
  WidgetTester tester, {
  required _MemoryStore store,
  List<LineOfSightEndpoint> candidates = const [],
  TerrainTileLoader? loader,
}) async {
  final settings = AppSettingsService();
  await tester.runAsync(settings.loadSettings);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: MeshCoreConnector()),
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(
          value: MapTileCacheService(appSettingsService: settings),
        ),
      ],
      child: MaterialApp(
        theme: MeshTheme.light(),
        locale: const Locale('en'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: AntennaCoverageScreen(
          candidates: candidates,
          store: store,
          service: AntennaCoverageService(
            tileLoader: loader ?? (_) async => _flatTile,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return settings;
}

/// Lets the isolate calculation finish, pumping until [finder] shows.
Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 120 && finder.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 250)),
    );
    await tester.pump();
  }
  expect(finder, findsWidgets);
}

/// Runs sheet and dialog animations without waiting for map tiles to settle.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Finder _inSightText() => find.textContaining('% in line of sight');

void main() {
  final tempDir = Directory.systemTemp.createTempSync('coverage_test');

  setUp(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => tempDir.path,
        );
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });

  testWidgets('shows how to add a site when there are no layers', (
    tester,
  ) async {
    await _pumpScreen(tester, store: _MemoryStore());
    expect(find.text(_l10n.coverage_emptyTitle), findsOneWidget);
    expect(find.text(_l10n.coverage_emptyHint), findsOneWidget);
  });

  testWidgets('a saved layer is calculated and drawn on the map', (
    tester,
  ) async {
    final store = _MemoryStore([_site]);
    await _pumpScreen(tester, store: store);
    expect(find.text('Mountain'), findsOneWidget);

    await _waitFor(tester, _inSightText());
    final layer = tester.widget<OverlayImageLayer>(
      find.byType(OverlayImageLayer),
    );
    expect(layer.overlayImages, hasLength(1));
  });

  testWidgets('tapping a node adds a named layer and saves it', (tester) async {
    final store = _MemoryStore();
    await _pumpScreen(
      tester,
      store: store,
      candidates: const [
        LineOfSightEndpoint(label: 'Repeater X', point: LatLng(59.2, 6.05)),
      ],
    );

    await tester.tap(find.byTooltip('Repeater X'));
    await tester.pump();
    expect(store.layers, hasLength(1));
    expect(store.layers.single.name, 'Repeater X');
    expect(store.layers.single.latitude, 59.2);
    await _waitFor(tester, _inSightText());
  });

  testWidgets('hiding a layer removes its overlay and is saved', (
    tester,
  ) async {
    final store = _MemoryStore([_site]);
    await _pumpScreen(tester, store: store);
    await _waitFor(tester, _inSightText());

    await tester.tap(find.byTooltip(_l10n.coverage_hideLayer));
    await tester.pump();
    final layer = tester.widget<OverlayImageLayer>(
      find.byType(OverlayImageLayer),
    );
    expect(layer.overlayImages, isEmpty);
    expect(store.layers.single.visible, isFalse);
    expect(find.byTooltip(_l10n.coverage_showLayer), findsOneWidget);
  });

  testWidgets('a failed terrain download offers a retry', (tester) async {
    var attempts = 0;
    await _pumpScreen(
      tester,
      store: _MemoryStore([_site]),
      loader: (_) async {
        attempts++;
        throw Exception('offline');
      },
    );
    await _waitFor(tester, find.text(_l10n.coverage_failed));
    final failedAttempts = attempts;

    await tester.tap(find.text(_l10n.common_retry));
    await tester.pump();
    await _waitFor(tester, find.text(_l10n.coverage_failed));
    expect(attempts, greaterThan(failedAttempts));
  });

  testWidgets('removing a layer asks first', (tester) async {
    final store = _MemoryStore([_site]);
    await _pumpScreen(
      tester,
      store: store,
      loader: (_) => Completer<Uint8List>().future,
    );

    await tester.tap(find.byTooltip(_l10n.coverage_layerActions).last);
    await _settle(tester);
    await tester.tap(find.text(_l10n.common_remove));
    await _settle(tester);
    expect(find.text(_l10n.coverage_removeTitle), findsOneWidget);

    await tester.tap(find.text(_l10n.common_remove).last);
    await _settle(tester);
    expect(store.layers, isEmpty);
    expect(find.text(_l10n.coverage_emptyTitle), findsOneWidget);
  });

  testWidgets('the map type button switches to OpenTopoMap', (tester) async {
    final settings = await _pumpScreen(
      tester,
      store: _MemoryStore(),
    );

    await tester.tap(find.byTooltip(_l10n.map_mapType));
    await _settle(tester);
    await tester.tap(find.text('OpenTopoMap'));
    await _settle(tester);

    expect(settings.settings.mapRasterSourceId, 'opentopomap');
    expect(find.textContaining('© OpenTopoMap'), findsOneWidget);
  });
}
