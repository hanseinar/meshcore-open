import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/models/channel.dart';
import 'package:meshcore_open/models/channel_message.dart';
import 'package:meshcore_open/screens/channels_screen.dart';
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
import 'package:meshcore_open/theme/mesh_theme.dart';

final _radioKey = Uint8List.fromList(List<int>.generate(32, (i) => 0xA0 + i));
final _radioHex = pubKeyToHex(_radioKey);

Uint8List _psk(int seed) =>
    Uint8List.fromList(List<int>.generate(16, (i) => seed + i));

/// Local arrival times, an hour apart.
final _base = DateTime(2026, 11, 20, 12);
DateTime _arrived(int hours) => _base.add(Duration(hours: hours));

ChannelMessage _channelMessage(
  int slot,
  String text, {
  required DateTime sentAt,
  required DateTime receivedAt,
}) => ChannelMessage(
  senderName: 'Bob',
  text: text,
  timestamp: sentAt,
  receivedAt: receivedAt,
  isOutgoing: false,
  status: ChannelMessageStatus.sent,
  channelIndex: slot,
);

/// Seeds the remembered radio with channels (slots in map order) and
/// contacts, each with its saved messages.
Future<void> _seed({
  Map<String, List<ChannelMessage> Function(int slot)> channelMessages =
      const {},
}) async {
  final channelStore = ChannelStore()..setPublicKeyHex = _radioHex;
  final messageStore = ChannelMessageStore()..setPublicKeyHex = _radioHex;
  final channels = <Channel>[];
  var slot = 0;
  for (final entry in channelMessages.entries) {
    final channel = Channel(index: slot, name: entry.key, psk: _psk(slot * 16));
    channels.add(channel);
    await messageStore.saveChannelMessages(
      channel.storageId!,
      entry.value(slot),
    );
    slot++;
  }
  await channelStore.saveChannels(channels);
  await channelStore.saveSlotChannelIds({
    for (final c in channels) c.index: c.storageId!,
  });

  await (ContactStore()..setPublicKeyHex = _radioHex).saveContacts([]);

  await LastRadioStore().save(
    LastRadio(
      publicKeyHex: _radioHex,
      name: 'Base',
      transport: LastRadio.transportBle,
      bleRemoteId: 'AA:BB:CC:DD:EE:FF',
      savedAt: DateTime.fromMillisecondsSinceEpoch(1700000000000),
    ),
  );
  ChannelMessageStore().forgetArchive();
  MessageStore().forgetArchive();
}

/// Restores the seeded radio into a connector that never connects.
Future<MeshCoreConnector> _connector(WidgetTester tester) async {
  final connector = MeshCoreConnector();
  addTearDown(connector.dispose);
  await tester.runAsync(connector.restoreLastRadio);
  return connector;
}

Future<void> _pumpScreen(
  WidgetTester tester,
  MeshCoreConnector connector,
  UiViewStateService viewState,
  AppSettingsService settings,
  Widget home,
) async {
  final storage = StorageService();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: connector),
        ChangeNotifierProvider.value(value: MessageRetryService()),
        ChangeNotifierProvider.value(value: PathHistoryService(storage)),
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: BleDebugLogService()),
        ChangeNotifierProvider.value(value: AppDebugLogService()),
        ChangeNotifierProvider.value(value: ChatTextScaleService()),
        ChangeNotifierProvider.value(value: TranslationService(settings)),
        ChangeNotifierProvider.value(value: viewState),
        Provider.value(value: storage),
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
        home: home,
      ),
    ),
  );
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final tempDir = Directory.systemTemp.createTempSync('hidden_channels_test');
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

  /// Three channels: #quiet has an old message, #busy has one after the
  /// hide time, #normal is never hidden.
  Future<AppSettingsService> pumpChannels(
    WidgetTester tester, {
    Map<String, DateTime> hidden = const {},
    Set<String> kept = const {},
  }) async {
    await _seed(
      channelMessages: {
        '#quiet': (slot) => [
          _channelMessage(
            slot,
            'old',
            sentAt: _arrived(0),
            receivedAt: _arrived(0),
          ),
        ],
        '#busy': (slot) => [
          _channelMessage(
            slot,
            'new',
            sentAt: _arrived(3),
            receivedAt: _arrived(3),
          ),
        ],
        '#normal': (_) => [],
      },
    );
    final settings = AppSettingsService();
    await tester.runAsync(settings.loadSettings);
    for (final entry in hidden.entries) {
      await tester.runAsync(
        () => settings.hideChannel(
          entry.key,
          at: entry.value,
          keep: kept.contains(entry.key),
        ),
      );
    }
    final connector = await _connector(tester);
    final viewState = UiViewStateService()
      ..setChannelsSortOption(ChannelSortOption.manual);
    await _pumpScreen(
      tester,
      connector,
      viewState,
      settings,
      const ChannelsScreen(),
    );
    return settings;
  }

  testWidgets('a hidden channel is left out until a message arrives', (
    tester,
  ) async {
    await pumpChannels(
      tester,
      hidden: {'#quiet': _arrived(1), '#busy': _arrived(1)},
    );

    // #busy got a message after it was hidden, so it shows again.
    expect(find.text('#quiet'), findsNothing);
    expect(find.text('#busy'), findsOneWidget);
    expect(find.text('#normal'), findsOneWidget);
    expect(find.text('1 hidden channel'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Choose lists every channel; Apply hides and unhides', (
    tester,
  ) async {
    final settings = await pumpChannels(
      tester,
      hidden: {'#quiet': _arrived(1)},
    );

    await tester.tap(find.byKey(const ValueKey('channels_toggle_hidden')));
    await tester.pumpAndSettle();
    // Every channel is listed with a tick for hidden.
    expect(find.byType(CheckboxListTile), findsNWidgets(3));
    final quiet = find.widgetWithText(CheckboxListTile, '#quiet');
    final normal = find.widgetWithText(CheckboxListTile, '#normal');
    expect(tester.widget<CheckboxListTile>(quiet).value, isTrue);
    expect(tester.widget<CheckboxListTile>(normal).value, isFalse);

    await tester.tap(quiet);
    await tester.tap(normal);
    await tester.pump();
    // Nothing changes before Apply.
    expect(settings.channelHiddenAt('#quiet'), isNotNull);
    expect(settings.channelHiddenAt('#normal'), isNull);

    await tester.tap(find.byKey(const ValueKey('hidden_channels_apply')));
    await tester.pumpAndSettle();
    expect(settings.channelHiddenAt('#quiet'), isNull);
    expect(settings.channelHiddenAt('#normal'), isNotNull);
    expect(find.text('#quiet'), findsOneWidget);
    expect(find.text('#normal'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Cancel leaves the hidden channels as they were', (tester) async {
    final settings = await pumpChannels(
      tester,
      hidden: {'#quiet': _arrived(1)},
    );

    await tester.tap(find.byKey(const ValueKey('channels_toggle_hidden')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckboxListTile, '#quiet'));
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(settings.channelHiddenAt('#quiet'), isNotNull);
    expect(find.text('#quiet'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('search finds hidden channels', (tester) async {
    await pumpChannels(tester, hidden: {'#quiet': _arrived(1)});

    await tester.enterText(find.byType(TextField), 'qui');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('#quiet'), findsOneWidget);
    // The hidden-count row is not shown while searching.
    expect(find.text('1 hidden channel'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('hiding from the long-press sheet hides the channel', (
    tester,
  ) async {
    final settings = await pumpChannels(tester);

    await tester.longPress(find.text('#normal'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('channel_action_hide')));
    await tester.pumpAndSettle();

    expect(settings.channelHiddenAt('#normal'), isNotNull);
    expect(find.text('#normal'), findsNothing);
    expect(find.text('1 hidden channel'), findsOneWidget);
    expect(find.textContaining('#normal hidden.'), findsOneWidget);

    // Undo restores it.
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(settings.channelHiddenAt('#normal'), isNull);
    expect(find.text('#normal'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the menu opens the same list', (tester) async {
    final settings = await pumpChannels(
      tester,
      hidden: {'#quiet': _arrived(1), '#normal': _arrived(1)},
    );
    expect(find.text('2 hidden channels'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('channels_choose_hidden')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckboxListTile, '#quiet'));
    await tester.tap(find.widgetWithText(CheckboxListTile, '#normal'));
    await tester.tap(find.byKey(const ValueKey('hidden_channels_apply')));
    await tester.pumpAndSettle();

    expect(settings.channelHiddenAt('#quiet'), isNull);
    expect(settings.channelHiddenAt('#normal'), isNull);
    expect(find.text('#quiet'), findsOneWidget);
    expect(find.text('#normal'), findsOneWidget);
    expect(find.textContaining('hidden channel'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a kept-hidden channel stays hidden when a message arrives', (
    tester,
  ) async {
    await pumpChannels(
      tester,
      hidden: {'#busy': _arrived(1)},
      kept: {'#busy'},
    );

    // #busy got a message after it was hidden, but it is kept hidden.
    expect(find.text('#busy'), findsNothing);
    expect(find.text('1 hidden channel'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Keep hidden from the long-press sheet, then Undo', (
    tester,
  ) async {
    final settings = await pumpChannels(tester);

    await tester.longPress(find.text('#busy'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('channel_action_keep_hidden')));
    await tester.pumpAndSettle();

    expect(settings.isChannelKeptHidden('#busy'), isTrue);
    expect(find.text('#busy'), findsNothing);
    expect(find.textContaining('#busy kept hidden.'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(settings.isChannelKeptHidden('#busy'), isFalse);
    expect(settings.channelHiddenAt('#busy'), isNull);
    expect(find.text('#busy'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Show in list ends keep hidden', (tester) async {
    final settings = await pumpChannels(
      tester,
      hidden: {'#busy': _arrived(1)},
      kept: {'#busy'},
    );

    await tester.tap(find.byKey(const ValueKey('channels_toggle_hidden')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckboxListTile, '#busy'));
    await tester.tap(find.byKey(const ValueKey('hidden_channels_apply')));
    await tester.pumpAndSettle();

    expect(settings.isChannelKeptHidden('#busy'), isFalse);
    expect(find.text('#busy'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
