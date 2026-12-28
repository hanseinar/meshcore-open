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
import 'package:meshcore_open/models/contact.dart';
import 'package:meshcore_open/models/message.dart';
import 'package:meshcore_open/screens/simple_mode/simple_conversation_screen.dart';
import 'package:meshcore_open/screens/simple_mode/simple_forgot_pin_screen.dart';
import 'package:meshcore_open/screens/simple_mode/simple_inbox_screen.dart';
import 'package:meshcore_open/screens/simple_mode/simple_mode_onboarding_screen.dart';
import 'package:meshcore_open/screens/simple_mode/simple_pick_recipient_screen.dart';
import 'package:meshcore_open/screens/simple_mode/simple_pin_screen.dart';
import 'package:meshcore_open/screens/simple_mode/simple_settings_screen.dart';
import 'package:meshcore_open/screens/simple_mode/simple_write_screen.dart';
import 'package:meshcore_open/screens/simple_mode_change_pin_screen.dart';
import 'package:meshcore_open/screens/simple_mode_setup_screen.dart';
import 'package:meshcore_open/services/simple_mode_service.dart';
import 'package:meshcore_open/storage/channel_message_store.dart';
import 'package:meshcore_open/storage/channel_store.dart';
import 'package:meshcore_open/storage/contact_store.dart';
import 'package:meshcore_open/storage/last_radio_store.dart';
import 'package:meshcore_open/storage/message_store.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:meshcore_open/storage/simple_mode_store.dart';
import 'package:meshcore_open/theme/mesh_theme.dart';

final _radioKey = Uint8List.fromList(List<int>.generate(32, (i) => 0xA0 + i));
final _radioHex = pubKeyToHex(_radioKey);
final _aliceKey = Uint8List.fromList(List<int>.generate(32, (i) => 0x10 + i));
final _bobKey = Uint8List.fromList(List<int>.generate(32, (i) => 0x30 + i));
final _psk = Uint8List.fromList(List<int>.generate(16, (i) => 0x40 + i));

final _l10n = lookupAppLocalizations(const Locale('en'));

Contact _person(Uint8List key, String name) => Contact(
  publicKey: key,
  name: name,
  type: advTypeChat,
  pathLength: 1,
  path: Uint8List.fromList([0x22]),
  lastSeen: DateTime.fromMillisecondsSinceEpoch(1700000000000),
);

Future<void> _seedRadio() async {
  final alice = _person(_aliceKey, 'Alice');
  final bob = _person(_bobKey, 'Bob');
  await (ContactStore()..setPublicKeyHex = _radioHex).saveContacts([
    alice,
    bob,
  ]);
  final channel = Channel(index: 0, name: 'Family', psk: _psk);
  final channelStore = ChannelStore()..setPublicKeyHex = _radioHex;
  await channelStore.saveChannels([channel]);
  await channelStore.saveSlotChannelIds({0: channel.storageId!});
  await (MessageStore()..setPublicKeyHex = _radioHex)
      .saveMessages(alice.publicKeyHex, [
        Message(
          senderKey: _aliceKey,
          text: 'dinner at five',
          timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
          isOutgoing: false,
          status: MessageStatus.delivered,
        ),
      ]);
  await LastRadioStore().save(
    LastRadio(
      publicKeyHex: _radioHex,
      name: 'Base',
      transport: LastRadio.transportUsb,
      savedAt: DateTime.fromMillisecondsSinceEpoch(1700000000000),
    ),
  );
}

/// Online, and records resends instead of sending.
class _RetryConnector extends MeshCoreConnector {
  final List<String> resent = [];

  @override
  bool get isConnected => true;

  @override
  Future<void> resendMessage(Contact contact, Message message) async {
    resent.add(message.messageId);
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }

  final List<String> deleted = [];

  @override
  Future<void> deleteChannelMessage(ChannelMessage message) async {
    deleted.add(message.messageId);
  }

  @override
  Future<void> resendChannelMessage(
    Channel channel,
    ChannelMessage message,
  ) async {
    resent.add(message.messageId);
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }
}

class _Harness {
  final MeshCoreConnector connector;
  final SimpleModeService service;

  _Harness(this.connector, this.service);
}

Future<_Harness> _harness(
  WidgetTester tester, {
  MeshCoreConnector? connector,
  Future<void> Function()? seedMore,
}) async {
  await tester.runAsync(_seedRadio);
  if (seedMore != null) await tester.runAsync(seedMore);
  connector ??= MeshCoreConnector();
  addTearDown(connector.dispose);
  await tester.runAsync(connector.restoreLastRadio);
  final service = SimpleModeService()
    ..load(existingInstall: true)
    ..attachConnector(connector);
  addTearDown(service.dispose);
  return _Harness(connector, service);
}

Widget _app(_Harness harness, Widget home) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: harness.connector),
      ChangeNotifierProvider.value(value: harness.service),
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
  );
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final tempDir = Directory.systemTemp.createTempSync('simple_screens_test');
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

  testWidgets('Write shows only the people and group chats on the list', (
    tester,
  ) async {
    final harness = await _harness(tester);
    await tester.runAsync(() async {
      await harness.service.setContactAllowed(pubKeyToHex(_aliceKey), true);
      await harness.service.setChannelAllowed(
        harness.connector.channels.single.storageId!,
        true,
      );
    });
    await tester.pumpWidget(_app(harness, const SimplePickRecipientScreen()));
    await _settle(tester);

    expect(find.text(_l10n.simpleMode_pickTitle), findsOneWidget);
    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('Bob'), findsNothing);
    expect(find.text('Family'), findsOneWidget);
    expect(find.text(_l10n.simpleMode_findOther), findsNothing);

    await tester.runAsync(() => harness.service.setFreeSearch(true));
    await _settle(tester);
    expect(find.text(_l10n.simpleMode_findOther), findsOneWidget);

    await tester.tap(find.text('Alice'));
    await _settle(tester);
    expect(find.byType(SimpleWriteScreen), findsOneWidget);
    expect(find.text(_l10n.simpleMode_writeTo('Alice')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Write with nobody on the list asks for an adult', (
    tester,
  ) async {
    final harness = await _harness(tester);
    await tester.pumpWidget(_app(harness, const SimplePickRecipientScreen()));
    await _settle(tester);
    expect(find.text(_l10n.simpleMode_pickEmpty), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Send and Save stay above the keyboard', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(tester.view.reset);
    const keyboardTop = 640.0 - 280.0;

    final harness = await _harness(tester);
    final alice = harness.connector.contacts.firstWhere(
      (c) => c.name == 'Alice',
    );
    final screens = <Widget, String>{
      SimpleWriteScreen(contact: alice): _l10n.simpleMode_send,
      const SimpleModeChangePinScreen(): _l10n.common_save,
    };
    for (final MapEntry(key: screen, value: label) in screens.entries) {
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpWidget(_app(harness, screen));
      await _settle(tester);
      final button = find.text(label);
      expect(tester.getRect(button).top, greaterThan(keyboardTop));

      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      await _settle(tester);
      expect(tester.getRect(button).bottom, lessThan(keyboardTop));
      // The field being typed in is still in view above the button.
      expect(
        tester.getRect(find.byType(EditableText).first).top,
        lessThan(tester.getRect(button).top),
      );

      // A long message makes the field grow; the button does not move.
      final before = tester.getRect(button);
      await tester.enterText(find.byType(EditableText).first, '1\n' * 12);
      await _settle(tester);
      expect(tester.getRect(button), before);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('Inbox lists conversations that open the whole thread', (
    tester,
  ) async {
    final harness = await _harness(tester);
    await tester.pumpWidget(_app(harness, const SimpleInboxScreen()));
    await _settle(tester);
    expect(find.text(_l10n.simpleMode_inboxEmptyTitle), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    await tester.runAsync(
      () => harness.service.setContactAllowed(pubKeyToHex(_aliceKey), true),
    );
    await tester.pumpWidget(_app(harness, const SimpleInboxScreen()));
    await _settle(tester);
    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('dinner at five'), findsOneWidget);

    await tester.tap(find.text('dinner at five'));
    await _settle(tester);
    expect(find.byType(SimpleConversationScreen), findsOneWidget);
    expect(find.text('dinner at five'), findsOneWidget);

    await tester.tap(find.text(_l10n.simpleMode_reply));
    await _settle(tester);
    expect(find.text(_l10n.simpleMode_writeTo('Alice')), findsOneWidget);
    // Offline the message can't be sent, and the page says so.
    expect(find.text(_l10n.simpleMode_cannotSend), findsOneWidget);

    // Back goes to the conversation, not to a separate list of messages.
    await tester.tap(find.text(_l10n.simpleMode_back));
    await _settle(tester);
    expect(find.byType(SimpleConversationScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Try again resends the failed message once, in place', (
    tester,
  ) async {
    final connector = _RetryConnector();
    final harness = await _harness(
      tester,
      connector: connector,
      seedMore: () async {
        await (MessageStore()..setPublicKeyHex = _radioHex)
            .saveMessages(pubKeyToHex(_aliceKey), [
              Message(
                senderKey: _radioKey,
                text: 'are you home',
                timestamp: DateTime.now().subtract(const Duration(minutes: 1)),
                isOutgoing: true,
                status: MessageStatus.failed,
                messageId: 'failed-1',
              ),
            ]);
      },
    );
    await tester.runAsync(() async {
      await harness.service.setContactAllowed(pubKeyToHex(_aliceKey), true);
    });
    final alice = connector.contacts.firstWhere((c) => c.name == 'Alice');
    await tester.pumpWidget(
      _app(harness, SimpleConversationScreen(contact: alice)),
    );
    await _settle(tester);
    expect(find.text('are you home'), findsOneWidget);

    final button = find.text(_l10n.simpleMode_tryAgain);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.tap(button);
    await tester.pump(const Duration(milliseconds: 400));
    expect(connector.resent, ['failed-1']);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Try again in a group chat replaces the failed message once', (
    tester,
  ) async {
    final connector = _RetryConnector();
    final channel = Channel(index: 0, name: 'Family', psk: _psk);
    final harness = await _harness(
      tester,
      connector: connector,
      seedMore: () async {
        await (ChannelMessageStore()..setPublicKeyHex = _radioHex)
            .saveChannelMessages(channel.storageId!, [
              ChannelMessage(
                senderName: 'Base',
                text: 'leaving now',
                timestamp: DateTime.now().subtract(const Duration(minutes: 1)),
                isOutgoing: true,
                status: ChannelMessageStatus.failed,
                messageId: 'failed-ch',
                channelIndex: 0,
              ),
            ]);
      },
    );
    await tester.runAsync(() async {
      await connector.loadAllChannelMessages();
      await harness.service.setChannelAllowed(channel.storageId!, true);
    });
    final family = connector.channels.firstWhere((c) => c.name == 'Family');
    await tester.pumpWidget(
      _app(harness, SimpleConversationScreen(channel: family)),
    );
    await _settle(tester);
    expect(find.text('leaving now'), findsOneWidget);

    final button = find.text(_l10n.simpleMode_tryAgain);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.tap(button);
    await tester.pump(const Duration(milliseconds: 400));
    expect(connector.deleted, ['failed-ch']);
    expect(connector.resent, ['failed-ch']);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('A wrong PIN is refused and cleared', (tester) async {
    final harness = await _harness(tester);
    await tester.pumpWidget(_app(harness, const SimplePinScreen()));
    await _settle(tester);
    for (final digit in '111111'.split('')) {
      await tester.tap(find.widgetWithText(OutlinedButton, digit));
      await tester.pump();
    }
    await _settle(tester);
    expect(find.text(_l10n.simpleMode_pinWrong), findsOneWidget);
    expect(harness.service.isSimple, isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Holding for 10 seconds puts the PIN back to 123456', (
    tester,
  ) async {
    final harness = await _harness(tester);
    await tester.runAsync(() => harness.service.changePin('424242'));
    await tester.pumpWidget(
      _app(
        harness,
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SimpleForgotPinScreen(),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await _settle(tester);

    final hold = tester.getCenter(find.text(_l10n.simpleMode_holdButton));
    // Letting go early changes nothing.
    var gesture = await tester.startGesture(hold);
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await gesture.up();
    await tester.pump();
    expect(harness.service.checkPin('424242'), isTrue);

    gesture = await tester.startGesture(hold);
    // The ticker starts on the first frame, so pump second by second.
    for (var i = 0; i < SimpleForgotPinScreen.holdTime.inSeconds + 3; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await gesture.up();
    await _settle(tester);
    expect(harness.service.checkPin(SimpleModeStore.defaultPin), isTrue);
    expect(find.byType(SimpleForgotPinScreen), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Simple Mode settings change the text size', (tester) async {
    final harness = await _harness(tester);
    await tester.pumpWidget(_app(harness, const SimpleSettingsScreen()));
    await _settle(tester);
    await tester.tap(find.text(_l10n.simpleMode_textSizeLargest));
    await _settle(tester);
    expect(harness.service.textSize, 2);
    expect(find.text(_l10n.simpleMode_advanced), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('The adult page sums up what Simple Mode shows', (tester) async {
    final harness = await _harness(tester);
    await tester.runAsync(
      () => harness.service.setContactAllowed(pubKeyToHex(_aliceKey), true),
    );
    await tester.pumpWidget(_app(harness, const SimpleModeSetupScreen()));
    await _settle(tester);
    expect(
      find.textContaining(_l10n.simpleMode_summaryLists(1, 0)),
      findsOneWidget,
    );
    expect(find.text(_l10n.simpleMode_contactsRow(1)), findsOneWidget);
    expect(find.text(_l10n.simpleMode_channelsRow(0)), findsOneWidget);

    await tester.tap(find.text(_l10n.simpleMode_freeSearch));
    await _settle(tester);
    expect(harness.service.config.freeSearch, isTrue);
    expect(
      find.textContaining(_l10n.simpleMode_summarySearchOn),
      findsOneWidget,
    );

    await tester.tap(find.text(_l10n.simpleMode_switchToSimple));
    await _settle(tester);
    expect(find.text(_l10n.simpleMode_switchConfirmTitle), findsOneWidget);
    await tester.tap(find.text(_l10n.common_cancel));
    await _settle(tester);
    expect(harness.service.isSimple, isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('First-time setup can be skipped to Advanced Mode', (
    tester,
  ) async {
    final harness = await _harness(tester);
    // As on a new install: nothing saved about Simple Mode yet.
    await tester.runAsync(() async {
      await PrefsManager.instance.remove('simple_mode_setup_done');
      await PrefsManager.instance.remove('simple_mode_enabled');
    });
    final fresh = SimpleModeService()
      ..load(existingInstall: false)
      ..attachConnector(harness.connector);
    addTearDown(fresh.dispose);
    expect(fresh.needsSetup, isTrue);
    await tester.pumpWidget(
      _app(
        _Harness(harness.connector, fresh),
        const SimpleModeOnboardingScreen(),
      ),
    );
    await _settle(tester);
    expect(find.text(_l10n.simpleMode_welcomeTitle), findsOneWidget);
    await tester.tap(find.text(_l10n.simpleMode_useAdvanced));
    await _settle(tester);
    expect(fresh.needsSetup, isFalse);
    expect(fresh.isSimple, isFalse);
    await tester.pumpWidget(const SizedBox());
  });
}
