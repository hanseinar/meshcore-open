// LA8DKA fork: pictures for the Norwegian user guide on
// la8dka.steinsland.net/meshcore/meshcore-open-la8dka/.
//
// Draws the screens the guide shows at phone size (1080 x 2400), in the dark
// theme with the app's own fonts and made-up Norwegian example data, so no
// real names need hiding. When LA8DKA_SHOTS names a folder, each screen is
// saved there as a PNG; the doc-screens CI job prints them to its log.
// Without LA8DKA_SHOTS the tests only check that the screens draw.

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/models/channel.dart';
import 'package:meshcore_open/models/channel_message.dart';
import 'package:meshcore_open/models/contact.dart';
import 'package:meshcore_open/models/message.dart';
import 'package:meshcore_open/screens/channel_chat_screen.dart';
import 'package:meshcore_open/screens/connect_screen.dart';
import 'package:meshcore_open/screens/repeater_timing_screen.dart';
import 'package:meshcore_open/screens/simple_mode/simple_conversation_screen.dart';
import 'package:meshcore_open/screens/simple_mode/simple_home_screen.dart';
import 'package:meshcore_open/screens/simple_mode/simple_inbox_screen.dart';
import 'package:meshcore_open/services/app_debug_log_service.dart';
import 'package:meshcore_open/services/app_settings_service.dart';
import 'package:meshcore_open/services/ble_debug_log_service.dart';
import 'package:meshcore_open/services/chat_text_scale_service.dart';
import 'package:meshcore_open/services/image_codec_service.dart';
import 'package:meshcore_open/services/map_tile_cache_service.dart';
import 'package:meshcore_open/services/message_retry_service.dart';
import 'package:meshcore_open/services/network_map/network_map_upload_service.dart';
import 'package:meshcore_open/services/path_history_service.dart';
import 'package:meshcore_open/services/received_image_store.dart';
import 'package:meshcore_open/services/repeater_timing_tuner.dart';
import 'package:meshcore_open/services/simple_mode_service.dart';
import 'package:meshcore_open/services/storage_service.dart';
import 'package:meshcore_open/services/timeout_prediction_service.dart';
import 'package:meshcore_open/services/translation_service.dart';
import 'package:meshcore_open/services/ui_view_state_service.dart';
import 'package:meshcore_open/storage/channel_message_store.dart';
import 'package:meshcore_open/storage/channel_store.dart';
import 'package:meshcore_open/storage/contact_store.dart';
import 'package:meshcore_open/storage/last_radio_store.dart';
import 'package:meshcore_open/storage/message_store.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:meshcore_open/storage/region_store.dart';
import 'package:meshcore_open/theme/mesh_theme.dart';

final _l10n = lookupAppLocalizations(const Locale('en'));

final _radioKey = Uint8List.fromList(List<int>.generate(32, (i) => 0xA0 + i));
final _radioHex = pubKeyToHex(_radioKey);
final _kariKey = Uint8List.fromList(List<int>.generate(32, (i) => 0x10 + i));
final _perKey = Uint8List.fromList(List<int>.generate(32, (i) => 0x30 + i));
final _familyPsk = Uint8List.fromList(List<int>.generate(16, (i) => 0x40 + i));

const _selfName = 'Ola';

/// Online, without a real radio behind it.
class _OnlineConnector extends MeshCoreConnector {
  @override
  bool get isConnected => true;
}

/// Online and reported as connected, for the Simple Mode start screen.
class _ConnectedConnector extends _OnlineConnector {
  @override
  MeshCoreConnectionState get state => MeshCoreConnectionState.connected;

  @override
  String? get selfName => _selfName;
}

/// Offline, for the Connect a radio screen.
class _OfflineConnector extends MeshCoreConnector {
  @override
  Future<List<String>> listUsbPorts() async => <String>[];

  @override
  Future<void> stopScan() async {}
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

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _clear(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

Widget _app(List<SingleChildWidget> providers, Widget home) {
  return RepaintBoundary(
    key: _shotKey,
    child: Builder(
      // A Norwegian phone shows the time with 24 hours.
      builder: (context) => MediaQuery(
        data: MediaQueryData.fromView(
          View.of(context),
        ).copyWith(alwaysUse24HourFormat: true),
        child: MultiProvider(
          providers: providers,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: MeshTheme.dark(),
            locale: const Locale('en'),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: home,
          ),
        ),
      ),
    ),
  );
}

Contact _person(Uint8List key, String name) => Contact(
  publicKey: key,
  name: name,
  type: advTypeChat,
  pathLength: 1,
  path: Uint8List.fromList([0x22]),
  lastSeen: DateTime.now().subtract(const Duration(minutes: 20)),
);

Future<void> _saveLastRadio() => LastRadioStore().save(
  LastRadio(
    publicKeyHex: _radioHex,
    name: _selfName,
    transport: LastRadio.transportUsb,
    savedAt: DateTime.now().subtract(const Duration(days: 1)),
  ),
);

// ---------------------------------------------------------------- advanced

final _hjelmeland = Channel(
  index: 0,
  name: '#hjelmeland',
  psk: Channel.derivePskFromHashtag('hjelmeland'),
);
final _rogaland = Channel(
  index: 1,
  name: '#rogaland',
  psk: Channel.derivePskFromHashtag('rogaland'),
);

ChannelMessage _line(String sender, String text, int minutesAgo) {
  return ChannelMessage(
    senderName: sender,
    text: text,
    timestamp: DateTime.now().subtract(Duration(minutes: minutesAgo)),
    isOutgoing: sender == _selfName,
    status: ChannelMessageStatus.sent,
    channelIndex: 0,
    region: 'no-1133',
  );
}

Future<void> _seedAdvanced() async {
  await (ContactStore()..setPublicKeyHex = _radioHex).saveContacts([
    _person(_kariKey, 'Kari'),
    _person(_perKey, 'Per'),
  ]);
  final channelStore = ChannelStore()..setPublicKeyHex = _radioHex;
  await channelStore.saveChannels([_hjelmeland, _rogaland]);
  await channelStore.saveSlotChannelIds({
    0: _hjelmeland.storageId!,
    1: _rogaland.storageId!,
  });
  await (ChannelMessageStore()..setPublicKeyHex = _radioHex)
      .saveChannelMessages(_hjelmeland.storageId!, [
        _line('Kari', 'Har noen prøvd den nye repeateren på Tau?', 180),
        _line('Per', 'Ja, den kommer fint inn herfra.', 170),
        _line(_selfName, 'Samme her, to hopp til Stavanger.', 160),
        _line('Kari', 'Takk! Da flytter jeg antennen opp i morgen.', 150),
        _line('Per', 'Husk kanalsjekken etterpå.', 120),
        _line('Per', 'God morgen! Er det noen som hører meg fra Fister?', 42),
        _line('Kari', 'Hører deg fint her i sentrum.', 38),
        _line(_selfName, 'QRV fra Årdal, kommer via Valaheia.', 30),
        _line('Kari', 'Fint. Ses på fjellet i helga?', 12),
      ]);
  RegionStore().saveRegions([
    'eu',
    'no',
    'no-vest',
    'no-11',
    'no-1133',
    'no-sor',
  ]);
  await _saveLastRadio();
  ChannelMessageStore().forgetArchive();
  MessageStore().forgetArchive();
}

Future<MeshCoreConnector> _pumpChannel(WidgetTester tester) async {
  await tester.runAsync(_seedAdvanced);
  final connector = _OnlineConnector();
  addTearDown(connector.dispose);
  final storage = StorageService();
  final settings = AppSettingsService();
  await tester.runAsync(() async {
    await connector.restoreLastRadio();
    await settings.loadSettings();
    await settings.setQuickMessages([
      'QRV',
      'På vei',
      'Framme nå',
      'Hører deg godt',
    ]);
    await connector.setChannelRegion(0, 'no-1133');
    await connector.setChannelRegion(1, 'no-11');
  });
  final channel = connector.channels.firstWhere((c) => c.name == '#hjelmeland');
  await tester.pumpWidget(
    _app([
      Provider<StorageService>.value(value: storage),
      ChangeNotifierProvider<MeshCoreConnector>.value(value: connector),
      ChangeNotifierProvider.value(value: MessageRetryService()),
      ChangeNotifierProvider.value(value: PathHistoryService(storage)),
      ChangeNotifierProvider.value(value: settings),
      ChangeNotifierProvider.value(value: BleDebugLogService()),
      ChangeNotifierProvider.value(value: AppDebugLogService()),
      ChangeNotifierProvider.value(value: ChatTextScaleService()),
      ChangeNotifierProvider.value(value: TranslationService(settings)),
      ChangeNotifierProvider.value(value: UiViewStateService()),
      ChangeNotifierProvider.value(
        value: MapTileCacheService(appSettingsService: settings),
      ),
      ChangeNotifierProvider.value(value: TimeoutPredictionService(storage)),
      ChangeNotifierProvider.value(value: ImageCodecService(settings)),
      ChangeNotifierProvider.value(value: ReceivedImageStore()),
      ChangeNotifierProvider.value(
        value: NetworkMapUploadService(
          connector: connector,
          settings: settings,
        ),
      ),
    ], ChannelChatScreen(channel: channel)),
  );
  await _settle(tester);
  return connector;
}

// ------------------------------------------------------------ tune delays

TuneNeighbour _n(int id, double snr, int heard) => TuneNeighbour(
  prefix: Uint8List.fromList([0xA0 + id, 0x1B, 0x2C, 0x3D]),
  lastHeardSecs: heard,
  snr: snr,
);

/// A repeater four hops away that answers every request after 3 s.
class _SlowLink implements RepeaterTuneLink {
  final Map<String, String> values = {
    'txdelay': '0.5',
    'direct.txdelay': '0.3',
    'rxdelay': '0',
  };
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
    await Future<void>.delayed(_reply);
    return NeighbourPage(table.length, table.sublist(offset));
  }

  @override
  Future<int> uptimeSecs({required bool flood}) async {
    await Future<void>.delayed(_reply);
    return 30 * 3600;
  }
}

final _repeater = Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => i + 1)),
  name: 'NO-4130 Eksempelnuten',
  type: advTypeRepeater,
  pathLength: 4,
  path: Uint8List.fromList([1, 2, 3, 4]),
  lastSeen: DateTime.fromMillisecondsSinceEpoch(0),
);

// ------------------------------------------------------------ simple mode

final _family = Channel(index: 0, name: 'Familien', psk: _familyPsk);

Future<void> _seedSimple() async {
  final mamma = _person(_kariKey, 'Mamma');
  final pappa = _person(_perKey, 'Pappa');
  await (ContactStore()..setPublicKeyHex = _radioHex).saveContacts([
    mamma,
    pappa,
  ]);
  final channelStore = ChannelStore()..setPublicKeyHex = _radioHex;
  await channelStore.saveChannels([_family]);
  await channelStore.saveSlotChannelIds({0: _family.storageId!});
  final now = DateTime.now();
  final messages = MessageStore()..setPublicKeyHex = _radioHex;
  await messages.saveMessages(mamma.publicKeyHex, [
    Message(
      senderKey: _kariKey,
      text: 'Hvor er du nå?',
      timestamp: now.subtract(const Duration(minutes: 50)),
      isOutgoing: false,
      status: MessageStatus.delivered,
    ),
    Message(
      senderKey: _radioKey,
      text: 'På skolen. Kommer hjem klokka tre.',
      timestamp: now.subtract(const Duration(minutes: 46)),
      isOutgoing: true,
      status: MessageStatus.delivered,
      messageId: 'doc-out-1',
    ),
    Message(
      senderKey: _kariKey,
      text: 'Fint. Middag klokka fem.',
      timestamp: now.subtract(const Duration(minutes: 8)),
      isOutgoing: false,
      status: MessageStatus.delivered,
    ),
  ]);
  await messages.saveMessages(pappa.publicKeyHex, [
    Message(
      senderKey: _perKey,
      text: 'Husk jakka i dag, det er kaldt.',
      timestamp: now.subtract(const Duration(hours: 3)),
      isOutgoing: false,
      status: MessageStatus.delivered,
    ),
  ]);
  await (ChannelMessageStore()..setPublicKeyHex = _radioHex)
      .saveChannelMessages(_family.storageId!, [
        ChannelMessage(
          senderName: 'Pappa',
          text: 'Jeg handler på vei hjem.',
          timestamp: now.subtract(const Duration(minutes: 25)),
          isOutgoing: false,
          status: ChannelMessageStatus.sent,
          channelIndex: 0,
        ),
      ]);
  await _saveLastRadio();
  ChannelMessageStore().forgetArchive();
  MessageStore().forgetArchive();
}

Future<(MeshCoreConnector, SimpleModeService)> _simple(
  WidgetTester tester,
) async {
  await tester.runAsync(_seedSimple);
  final connector = _ConnectedConnector();
  addTearDown(connector.dispose);
  await tester.runAsync(() async {
    await connector.restoreLastRadio();
    await connector.loadAllChannelMessages();
  });
  final service = SimpleModeService()
    ..load(existingInstall: true)
    ..attachConnector(connector);
  addTearDown(service.dispose);
  await tester.runAsync(() async {
    await service.setContactAllowed(pubKeyToHex(_kariKey), true);
    await service.setContactAllowed(pubKeyToHex(_perKey), true);
    await service.setChannelAllowed(_family.storageId!, true);
  });
  return (connector, service);
}

Future<void> _pumpSimple(
  WidgetTester tester,
  (MeshCoreConnector, SimpleModeService) harness,
  Widget home,
) async {
  await tester.pumpWidget(
    _app([
      ChangeNotifierProvider<MeshCoreConnector>.value(value: harness.$1),
      ChangeNotifierProvider<SimpleModeService>.value(value: harness.$2),
    ], home),
  );
  await _settle(tester);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final tempDir = Directory.systemTemp.createTempSync('doc_screens_test');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (call) async => tempDir.path,
      );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    ChannelMessageStore().forgetArchive();
    MessageStore().forgetArchive();
  });

  testWidgets('Connect a radio, TCP tab', (tester) async {
    _phone(tester);
    await _loadFonts(tester);
    final connector = _OfflineConnector();
    addTearDown(connector.dispose);
    await tester.pumpWidget(
      _app([
        ChangeNotifierProvider<MeshCoreConnector>.value(value: connector),
        ChangeNotifierProvider<AppSettingsService>(
          create: (_) => AppSettingsService(),
        ),
      ], const ConnectScreen(initialTransport: MeshCoreTransportType.tcp)),
    );
    await _settle(tester);
    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.at(0), '192.168.1.50');
    await tester.enterText(fields.at(1), '5000');
    FocusManager.instance.primaryFocus?.unfocus();
    await _settle(tester);
    await _shot(tester, 'app-connect');
    await _clear(tester);
  });

  testWidgets('Channel chat with Quick message open', (tester) async {
    _phone(tester);
    await _loadFonts(tester);
    await _pumpChannel(tester);
    expect(find.text('Fint. Ses på fjellet i helga?'), findsOneWidget);
    await tester.tap(find.byTooltip(_l10n.chat_selectSendAction));
    await _settle(tester);
    await tester.tap(find.text(_l10n.quickMessages_action));
    await _settle(tester);
    expect(find.text('Hører deg godt'), findsOneWidget);
    await _shot(tester, 'app-hurtigmelding');
    await _clear(tester);
  });

  testWidgets('Select a region in a channel', (tester) async {
    _phone(tester);
    await _loadFonts(tester);
    final connector = await _pumpChannel(tester);
    expect(connector.getChannelRegion(0), 'no-1133');
    await tester.tap(find.text('#hjelmeland').first);
    await _settle(tester);
    expect(find.text(_l10n.channels_regionSelect_Title), findsOneWidget);
    expect(find.text('no-1133'), findsWidgets);
    await _shot(tester, 'app-velg-region');
    await _clear(tester);
  });

  testWidgets('Tune delays recommends new values', (tester) async {
    _phone(tester);
    await _loadFonts(tester);
    var now = DateTime(2026, 12, 13, 12);
    final link = _SlowLink();
    await tester.pumpWidget(
      _app([
        ChangeNotifierProvider<MeshCoreConnector>(
          create: (_) => _OnlineConnector(),
        ),
      ], const Scaffold(body: SizedBox())),
    );
    final context = tester.element(find.byType(Scaffold));
    Navigator.of(context).push(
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
    await tester.tap(find.text(_l10n.timingTune_start));
    await tester.pump();
    for (var i = 0; i < 134; i++) {
      now = now.add(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text(_l10n.timingTune_changeTitle), findsOneWidget);
    await _shot(tester, 'app-tune-delays');
    await _clear(tester);
  });

  testWidgets('Simple Mode start screen', (tester) async {
    _phone(tester);
    await _loadFonts(tester);
    final harness = await _simple(tester);
    await _pumpSimple(tester, harness, const SimpleHomeScreen());
    expect(find.text(_l10n.simpleMode_write), findsOneWidget);
    await _shot(tester, 'app-enkel-start');
    await _clear(tester);
  });

  testWidgets('Simple Mode inbox', (tester) async {
    _phone(tester);
    await _loadFonts(tester);
    final harness = await _simple(tester);
    await _pumpSimple(tester, harness, const SimpleInboxScreen());
    expect(find.text('Mamma'), findsOneWidget);
    await _shot(tester, 'app-enkel-meldinger');
    await _clear(tester);
  });

  testWidgets('Simple Mode conversation', (tester) async {
    _phone(tester);
    await _loadFonts(tester);
    final harness = await _simple(tester);
    final mamma = harness.$1.contacts.firstWhere((c) => c.name == 'Mamma');
    await _pumpSimple(
      tester,
      harness,
      SimpleConversationScreen(contact: mamma),
    );
    expect(find.text('Fint. Middag klokka fem.'), findsOneWidget);
    await _shot(tester, 'app-enkel-samtale');
    await _clear(tester);
  });
}
