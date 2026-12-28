import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/models/contact.dart';
import 'package:meshcore_open/screens/map_screen.dart';
import 'package:meshcore_open/services/app_settings_service.dart';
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
  Widget buildTileLayer(BuildContext context, {double opacity = 1}) =>
      const SizedBox.shrink();
}

Contact _repeater({DateTime? lastSeen}) => Contact(
  publicKey: Uint8List.fromList([0xDA, 0x4D, ...List.filled(30, 1)]),
  name: 'NO-4130 Test',
  type: advTypeRepeater,
  pathLength: 0,
  path: Uint8List(0),
  latitude: 59.25,
  longitude: 6.2,
  lastSeen: lastSeen ?? DateTime.now(),
);

void main() {
  late _Connector connector;
  late AppSettingsService settings;

  Future<void> openMap(WidgetTester tester, {Size? size}) async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    tester.view.physicalSize = size ?? const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    connector = _Connector()..nodes = [_repeater()];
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
      MultiProvider(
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
          home: const MapScreen(hideBackButton: true),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump();
  }

  testWidgets('live starts off, and shows what the radio hears when on', (
    tester,
  ) async {
    await openMap(tester);
    expect(find.byType(LivePacketLayer), findsNothing);

    await tester.tap(find.byTooltip('Live packets'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(settings.settings.mapShowLivePackets, isTrue);
    expect(find.text('Live: your radio'), findsOneWidget);

    connector.frames.add(
      Uint8List.fromList([0x88, 40, 200, 0x15, 0x41, 0xDA, 0x4D, 1, 2, 3]),
    );
    await tester.pump();
    final layer = tester.state<LivePacketLayerState>(
      find.byType(LivePacketLayer),
    );
    expect(layer.flights, hasLength(1));
    expect(layer.flights.single.route.stops, hasLength(2));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Live packets'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(LivePacketLayer), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Both explains the two symbols, and has the links button', (
    tester,
  ) async {
    await openMap(tester, size: const Size(320, 568));
    expect(find.byTooltip('Show Online Map Connections'), findsNothing);
    await tester.tap(find.byIcon(Icons.layers));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // The switch and the explanation both name them.
    expect(find.text('Radio (RF)'), findsWidgets);
    expect(find.text('Internet'), findsWidgets);
    expect(settings.settings.mapShowOnlineLinks, isFalse);
    await tester.tap(find.byTooltip('Show Online Map Connections'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(settings.settings.mapShowOnlineLinks, isTrue);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 30));
  });

  testWidgets('every node is a dot at any zoom; holding one shows it', (
    tester,
  ) async {
    await openMap(tester);
    connector.nodes = [
      for (var i = 0; i < 5; i++)
        Contact(
          publicKey: Uint8List.fromList([i + 1, ...List.filled(31, 7)]),
          name: 'Node $i',
          type: advTypeRepeater,
          pathLength: 0,
          path: Uint8List(0),
          latitude: 59.2 + 0.01 * (i + 1),
          longitude: 6.2,
          lastSeen: DateTime.now(),
        ),
    ];
    connector.notifyListeners();
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump();
    for (var i = 0; i < 4; i++) {
      expect(find.byType(MapNodeDot), findsNWidgets(5));
      expect(tester.getSize(find.byType(MapNodeDot).first), const Size(6, 6));
      await tester.tap(find.byTooltip('Zoom out'));
      await tester.pump(const Duration(milliseconds: 300));
    }
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byTooltip('Zoom in'));
      await tester.pump(const Duration(milliseconds: 300));
    }
    // Outside the dot, inside the 32 px touch area.
    await tester.longPressAt(
      tester.getCenter(find.byType(MapNodeDot).first) + const Offset(12, 0),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Heard on radio (RF)'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('a contact from the online map counts as not heard', () {
    expect(_repeater().heardOnRadio, isTrue);
    expect(
      _repeater(
        lastSeen: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      ).heardOnRadio,
      isFalse,
    );
  });
}
