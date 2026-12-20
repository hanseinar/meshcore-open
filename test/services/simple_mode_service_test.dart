import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/models/channel.dart';
import 'package:meshcore_open/models/contact.dart';
import 'package:meshcore_open/models/message.dart';
import 'package:meshcore_open/services/simple_mode_service.dart';
import 'package:meshcore_open/storage/channel_message_store.dart';
import 'package:meshcore_open/storage/channel_store.dart';
import 'package:meshcore_open/storage/contact_store.dart';
import 'package:meshcore_open/storage/last_radio_store.dart';
import 'package:meshcore_open/storage/message_store.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:meshcore_open/storage/simple_mode_store.dart';

final _radioKey = Uint8List.fromList(List<int>.generate(32, (i) => 0xA0 + i));
final _radioHex = pubKeyToHex(_radioKey);
final _aliceKey = Uint8List.fromList(List<int>.generate(32, (i) => 0x10 + i));
final _bobKey = Uint8List.fromList(List<int>.generate(32, (i) => 0x30 + i));
final _repeaterKey = Uint8List.fromList(
  List<int>.generate(32, (i) => 0x50 + i),
);
final _psk = Uint8List.fromList(List<int>.generate(16, (i) => 0x40 + i));

Contact _contact(Uint8List key, String name, int type) => Contact(
  publicKey: key,
  name: name,
  type: type,
  pathLength: 1,
  path: Uint8List.fromList([0x22]),
  lastSeen: DateTime.fromMillisecondsSinceEpoch(1700000000000),
);

Message _incoming(
  Uint8List from,
  String text,
  int seconds, {
  int? receivedSeconds,
}) => Message(
  senderKey: from,
  text: text,
  timestamp: DateTime.fromMillisecondsSinceEpoch(
    1700000000000 + seconds * 1000,
  ),
  receivedAt: DateTime.fromMillisecondsSinceEpoch(
    1700000000000 + (receivedSeconds ?? seconds) * 1000,
  ),
  isOutgoing: false,
  status: MessageStatus.delivered,
);

Future<void> _seedRadio() async {
  final alice = _contact(_aliceKey, 'Alice', advTypeChat);
  final bob = _contact(_bobKey, 'Bob', advTypeChat);
  final repeater = _contact(_repeaterKey, 'Hilltop', advTypeRepeater);
  await (ContactStore()..setPublicKeyHex = _radioHex).saveContacts([
    alice,
    bob,
    repeater,
  ]);
  final channel = Channel(index: 0, name: 'Family', psk: _psk);
  final channelStore = ChannelStore()..setPublicKeyHex = _radioHex;
  await channelStore.saveChannels([channel]);
  await channelStore.saveSlotChannelIds({0: channel.storageId!});
  final messages = MessageStore()..setPublicKeyHex = _radioHex;
  await messages.saveMessages(alice.publicKeyHex, [
    _incoming(_aliceKey, 'dinner at five', 2),
  ]);
  await messages.saveMessages(bob.publicKeyHex, [
    // Bob's clock is two days ahead, but his message arrived before Alice's.
    _incoming(_bobKey, 'hello from bob', 172800, receivedSeconds: 1),
  ]);
  await LastRadioStore().save(
    LastRadio(
      publicKeyHex: _radioHex,
      name: 'Base',
      transport: LastRadio.transportBle,
      bleRemoteId: 'AA:BB:CC:DD:EE:FF',
      savedAt: DateTime.fromMillisecondsSinceEpoch(1700000000000),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final tempDir = Directory.systemTemp.createTempSync('simple_mode_test');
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

  group('mode and setup', () {
    test('a new install needs setup and then starts in Simple Mode', () async {
      final service = SimpleModeService()..load(existingInstall: false);
      expect(service.needsSetup, isTrue);
      expect(service.isSimple, isFalse);

      await service.completeSetup(simple: true);
      expect(service.needsSetup, isFalse);
      expect(service.isSimple, isTrue);

      final again = SimpleModeService()..load(existingInstall: true);
      expect(again.needsSetup, isFalse);
      expect(again.isSimple, isTrue);
    });

    test('an existing install stays in Advanced Mode', () async {
      final service = SimpleModeService()..load(existingInstall: true);
      expect(service.needsSetup, isFalse);
      expect(service.isSimple, isFalse);
      await Future<void>.delayed(Duration.zero);

      final again = SimpleModeService()..load(existingInstall: false);
      expect(again.needsSetup, isFalse);
      expect(again.isSimple, isFalse);
    });

    test('skipping setup keeps Advanced Mode', () async {
      final service = SimpleModeService()..load(existingInstall: false);
      service.setSetupStep(2);
      await service.completeSetup(simple: false);
      expect(service.needsSetup, isFalse);
      expect(service.isSimple, isFalse);
      expect(service.setupStep, 0);
    });
  });

  group('PIN', () {
    test('starts at 123456, can be changed and reset', () async {
      final service = SimpleModeService()..load(existingInstall: false);
      expect(service.checkPin(SimpleModeStore.defaultPin), isTrue);
      expect(service.isDefaultPin, isTrue);

      await service.changePin('654321');
      expect(service.checkPin('654321'), isTrue);
      expect(service.checkPin(SimpleModeStore.defaultPin), isFalse);

      final again = SimpleModeService()..load(existingInstall: false);
      expect(again.checkPin('654321'), isTrue);
      expect(again.isDefaultPin, isFalse);

      await again.resetPin();
      expect(again.checkPin(SimpleModeStore.defaultPin), isTrue);
      final third = SimpleModeService()..load(existingInstall: false);
      expect(third.checkPin(SimpleModeStore.defaultPin), isTrue);
    });

    test('accepts six digits only', () async {
      final service = SimpleModeService()..load(existingInstall: false);
      expect(() => service.changePin('12345'), throwsArgumentError);
      expect(() => service.changePin('12345a'), throwsArgumentError);
      expect(SimpleModeStore.isValidPin('000000'), isTrue);
      expect(SimpleModeStore.isValidPin('1234567'), isFalse);
    });
  });

  test('text size steps are clamped and saved', () async {
    final service = SimpleModeService()..load(existingInstall: false);
    expect(service.textScale, 1.0);
    await service.setTextSize(9);
    expect(service.textSize, SimpleModeService.textScales.length - 1);
    final again = SimpleModeService()..load(existingInstall: false);
    expect(again.textSize, SimpleModeService.textScales.length - 1);
  });

  test('radio config survives a round trip through JSON', () {
    const config = SimpleModeRadioConfig(
      contactKeys: {'aa', 'bb'},
      channelIds: {'cc'},
      freeSearch: true,
    );
    final back = SimpleModeRadioConfig.fromJson(config.toJson());
    expect(back.contactKeys, {'aa', 'bb'});
    expect(back.channelIds, {'cc'});
    expect(back.freeSearch, isTrue);
    expect(back.showUnknown, isFalse);
    expect(SimpleModeRadioConfig.fromJson('junk').contactKeys, isEmpty);
  });

  testWidgets('lists, inbox and notifications follow the allowed set', (
    tester,
  ) async {
    await tester.runAsync(_seedRadio);
    final connector = MeshCoreConnector();
    addTearDown(connector.dispose);
    await tester.runAsync(connector.restoreLastRadio);
    expect(connector.contacts, hasLength(3));

    final service = SimpleModeService()
      ..load(existingInstall: true)
      ..attachConnector(connector);
    addTearDown(service.dispose);
    expect(service.hasRadio, isTrue);
    await tester.runAsync(() => service.setSimple(true));

    final alice = connector.getContactByPubKeyHex(pubKeyToHex(_aliceKey))!;
    final repeater = connector.getContactByPubKeyHex(
      pubKeyToHex(_repeaterKey),
    )!;
    final family = connector.channels.single;

    // Nothing allowed: nothing shown, nothing notifies.
    expect(service.allowedContacts(connector), isEmpty);
    expect(service.conversations(connector), isEmpty);
    expect(
      service.allowsContactNotification(connector, alice.publicKeyHex),
      isFalse,
    );
    expect(service.allowsChannelNotification(connector, 0), isFalse);

    await tester.runAsync(() async {
      await service.setContactAllowed(alice.publicKeyHex, true);
      // A repeater is never shown, even when its key is on the list.
      await service.setContactAllowed(repeater.publicKeyHex, true);
      await service.setChannelAllowed(family.storageId!, true);
    });
    expect(service.allowedContacts(connector).map((c) => c.name), ['Alice']);
    expect(service.allowedChannels(connector).single.name, 'Family');
    final conversations = service.conversations(connector);
    expect(conversations.map((c) => c.contact?.name), ['Alice']);
    expect(conversations.single.lastText, 'dinner at five');
    expect(conversations.single.lastOutgoing, isFalse);
    expect(
      service.allowsContactNotification(connector, alice.publicKeyHex),
      isTrue,
    );
    expect(
      service.allowsContactNotification(connector, pubKeyToHex(_bobKey)),
      isFalse,
    );
    expect(service.allowsChannelNotification(connector, 0), isTrue);

    // Messages from people not on the list, when the adult allows it.
    await tester.runAsync(() => service.setShowUnknown(true));
    // Newest by arrival, not by the sender's clock.
    expect(service.conversations(connector).map((c) => c.lastText), [
      'dinner at five',
      'hello from bob',
    ]);
    expect(
      service.allowsContactNotification(connector, pubKeyToHex(_bobKey)),
      isTrue,
    );

    // The lists are saved for this radio.
    final reloaded = SimpleModeService()
      ..load(existingInstall: true)
      ..attachConnector(connector);
    addTearDown(reloaded.dispose);
    expect(reloaded.config.contactKeys, contains(alice.publicKeyHex));
    expect(reloaded.config.showUnknown, isTrue);

    // Advanced Mode lets every notification through.
    await tester.runAsync(() => service.setSimple(false));
    expect(
      service.allowsContactNotification(connector, pubKeyToHex(_bobKey)),
      isTrue,
    );
  });
}
