// LA8DKA fork: pictures of the radio pages for the Norwegian user guide.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/screens/radios_screen.dart';
import 'package:meshcore_open/services/app_settings_service.dart';
import 'package:meshcore_open/services/remote_radio/remote_links.dart';
import 'package:meshcore_open/services/remote_radio/remote_radio_models.dart';
import 'package:meshcore_open/services/remote_radio/remote_radio_store.dart';
import 'package:meshcore_open/storage/last_radio_store.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:meshcore_open/theme/mesh_theme.dart';
import 'package:meshcore_open/utils/platform_info.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_remote_pc.dart';

LastRadio _radio(String host) => LastRadio(
  publicKeyHex: 'key-of-$host-0123456789',
  name: 'Hjemme',
  transport: LastRadio.transportTcp,
  tcpHost: host,
  tcpPort: 1,
  savedAt: DateTime(2026),
);

class _Connector extends MeshCoreConnector {
  MeshCoreConnectionState now = MeshCoreConnectionState.disconnected;
  LastRadio? last;
  int disconnects = 0;

  /// The PC answers for these, but the connection fails all the same.
  final Set<String> failing = {};

  @override
  MeshCoreConnectionState get state => now;

  @override
  bool get isConnected => now == MeshCoreConnectionState.connected;

  @override
  LastRadio? get lastRadio => last;

  @override
  String? get lastRadioName => last?.name;

  @override
  String? get selfName => isConnected ? last?.name : null;

  @override
  Future<void> connectTcp({required String host, required int port}) async {
    if (failing.contains(host)) throw StateError('no SELF_INFO');
    last = _radio(host);
    now = MeshCoreConnectionState.connected;
    notifyListeners();
  }

  @override
  Future<bool> reconnectToLastRadio() async {
    await connectTcp(host: last!.tcpHost!, port: 1);
    return true;
  }

  @override
  Future<void> disconnect({
    bool manual = true,
    bool skipBleDeviceDisconnect = false,
  }) async {
    disconnects++;
    now = MeshCoreConnectionState.disconnected;
    notifyListeners();
  }
}

final _shotKey = GlobalKey();

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
}

/// Loads every font the app ships (Inter, JetBrains Mono, Material icons and
/// the rest of FontManifest.json), so text and icons draw as in the app.
Future<void> _loadFonts(WidgetTester tester) async {
  await tester.runAsync(() async {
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
  testWidgets('radios at home', (tester) async {
    _phone(tester);
    await _loadFonts(tester);
    PlatformInfo.debugIsAndroidOverride = true;
    addTearDown(() => PlatformInfo.debugIsAndroidOverride = null);
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    final pc = FakeRemotePc(name: 'stue')
      ..radios.addAll({'a': ('Hjemme', true), 'b': ('Hytta', true)})
      ..found.addAll([
        {'kind': 'bluetooth', 'address': '1', 'name': 'T1000-E'},
        {'kind': 'usb', 'address': '2', 'name': 'Heltec V3'},
      ]);
    RemoteLinks.instance = pc.links();
    final connector = _Connector();
    await RemoteRadioStore().savePc(const RemotePc(id: 'pc', name: 'stue'));
    await connector.connectTcp(host: remoteHostFor('pc', 'a'), port: 1);
    Future<void> settle() async {
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await tester.pumpWidget(
      RepaintBoundary(
        key: _shotKey,
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider<MeshCoreConnector>.value(value: connector),
            ChangeNotifierProvider(create: (_) => AppSettingsService()),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: MeshTheme.dark(),
            locale: const Locale('nb'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const RadiosScreen(home: true),
          ),
        ),
      ),
    );
    await settle();
    expect(find.text('Hytta'), findsOneWidget);
    await _shot(tester, 'app-radioer');
    await tester.tap(find.text('Legg til radio'));
    await settle();
    expect(find.text('T1000-E'), findsOneWidget);
    await _shot(tester, 'app-legg-til-radio');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  });
}
