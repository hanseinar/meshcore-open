import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/review_mode/review_frames.dart';
import 'package:meshcore_open/review_mode/review_radio.dart';
import 'package:meshcore_open/services/app_settings_service.dart';
import 'package:meshcore_open/services/backup_service.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _waitFor(bool Function() condition, {int seconds = 10}) async {
  final end = DateTime.now().add(Duration(seconds: seconds));
  while (!condition()) {
    if (DateTime.now().isAfter(end)) fail('Timed out waiting for condition');
    await Future<void>.delayed(const Duration(milliseconds: 25));
  }
}

/// A radio on a live mesh: it answers one command at a time, as over
/// Bluetooth, while adverts and channel messages keep coming in.
class _BusyRadio extends ReviewRadio {
  _BusyRadio() : super(scheduledMessageInterval: const Duration(hours: 1)) {
    super.frames.listen(_out.add);
  }

  final _out = StreamController<Uint8List>.broadcast();
  final contactNames = <String, String>{};
  final channelNames = <int, String>{};

  /// Contacts it takes in before it says that its table is full.
  int? contactSpace;

  /// Commands it loses the first time they are sent.
  final loseOnce = <String>{};
  Timer? _traffic;
  Future<void> _queue = Future.value();
  int _count = 0;

  @override
  Stream<Uint8List> get frames => _out.stream;

  void startTraffic() {
    _traffic = Timer.periodic(const Duration(milliseconds: 40), (_) {
      _count++;
      _out.add(
        ReviewFrames.channelMessage(
          channelIndex: 0,
          sender: 'Neighbour',
          message: 'Message $_count',
          timestampSecs: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        ),
      );
      _out.add(Uint8List.fromList([pushCodeAdvert, ...hexToPubKey('ab' * 32)]));
    });
  }

  @override
  void handle(Uint8List frame) {
    _queue = _queue.then((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 8));
      _answer(frame);
    });
  }

  void _answer(Uint8List frame) {
    final key = frame.length > pubKeySize
        ? pubKeyToHex(Uint8List.fromList(frame.sublist(1, 1 + pubKeySize)))
        : '';
    switch (frame[0]) {
      case cmdGetContactByKey:
        // The neighbour whose advert just came in.
        _out.add(
          ReviewFrames.contact(
            publicKey: hexToPubKey('ab' * 32),
            type: advTypeChat,
            path: Uint8List(0),
            name: 'Neighbour',
            lastAdvertSecs: 1,
            latitudeE6: 0,
            longitudeE6: 0,
            lastModSecs: 1,
          ),
        );
        return;
      case cmdAddUpdateContact:
        if (loseOnce.remove(key)) return;
        final space = contactSpace;
        if (space != null &&
            contactNames.length >= space &&
            !contactNames.containsKey(key)) {
          _out.add(ReviewFrames.err(3));
          return;
        }
        contactNames[key] = key;
      case cmdRemoveContact:
        contactNames.remove(key);
      case cmdSetChannel:
        if (loseOnce.remove('channel ${frame[1]}')) return;
        final name = utf8.decode(
          frame.sublist(2, 34).takeWhile((b) => b != 0).toList(),
        );
        if (name.isEmpty) {
          channelNames.remove(frame[1]);
        } else {
          channelNames[frame[1]] = name;
        }
    }
    super.handle(frame);
  }

  @override
  void dispose() {
    _traffic?.cancel();
    super.dispose();
  }
}

// Not mostly zeros: the app takes such a key for corrupt flash.
String _keyOf(int i) => (i + 0x1000).toRadixString(16) + 'c5' * 30;

const _source =
    'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';

/// A backup of another radio with [contacts] contacts and [channels]
/// channels, and enough chats that restoring them takes a while.
String _backup({int contacts = 120, int channels = 7, int chats = 0}) {
  final prefix = _source.substring(0, 10);
  return jsonEncode({
    'format': 'meshcore-open-backup',
    'version': 1,
    'sourcePublicKey': _source,
    'items': [
      BackupItem.contacts.name,
      BackupItem.contactHistory.name,
      BackupItem.channels.name,
    ],
    'sections': {
      'contacts': {
        'preferences': {
          'contacts$prefix': [
            for (var i = 0; i < contacts; i++)
              {
                'publicKey': base64Encode(hexToPubKey(_keyOf(i))),
                'name': 'Contact $i',
                'type': 1,
                'flags': 0,
                'pathLength': -1,
                'path': '',
                'lastSeen': 1000,
              },
          ],
          for (var i = 0; i < chats; i++)
            'messages_$prefix${_keyOf(i)}': [
              {'text': 'Hello $i'},
            ],
        },
      },
      'channels': {
        'preferences': {
          'channels$prefix': [
            for (var i = 0; i < channels; i++)
              {
                'index': i,
                'name': '#home$i',
                'psk': base64Encode(List.filled(16, i + 1)),
                'unreadCount': 0,
              },
          ],
        },
      },
    },
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MeshCoreConnector connector;
  late _BusyRadio radio;
  late AppSettingsService settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    connector = MeshCoreConnector();
    radio = _BusyRadio();
    settings = AppSettingsService();
    connector.reviewRadioFactoryForTest = () => radio;
    await connector.connectReview();
    await _waitFor(
      () =>
          connector.hasLoadedContacts &&
          !connector.isLoadingContacts &&
          connector.hasLoadedChannels &&
          !connector.isLoadingChannels &&
          connector.contacts.length >= 6 &&
          !connector.isSyncingQueuedMessages,
    );
  });

  tearDown(() async {
    await connector.disconnect(manual: true);
    connector.dispose();
    settings.dispose();
    PrefsManager.reset();
  });

  final wantedContacts = {for (var i = 0; i < 120; i++) _keyOf(i)};
  final wantedChannels = {for (var i = 0; i < 7; i++) i: '#home$i'};
  final lists = {BackupItem.contacts, BackupItem.channels};

  test('every contact and channel reaches a radio on a busy mesh', () async {
    radio.startTraffic();
    final result = await const BackupService().restoreBackup(
      contents: _backup(chats: 3000),
      password: '',
      items: {...lists, BackupItem.contactHistory},
      connector: connector,
      appSettingsService: settings,
    );
    expect(radio.channelNames, wantedChannels);
    expect(radio.contactNames.keys.toSet(), containsAll(wantedContacts));
    expect(connector.channels.map((c) => c.name), wantedChannels.values);
    expect(result.contacts, (restored: 120, total: 120));
    expect(result.channels, (restored: 7, total: 7));
    expect(result.isComplete, isTrue);
  });

  test('commands the radio loses are sent again', () async {
    radio.loseOnce.addAll([_keyOf(5), 'channel 3']);
    final result = await const BackupService().restoreBackup(
      contents: _backup(),
      password: '',
      items: lists,
      connector: connector,
      appSettingsService: settings,
    );
    expect(radio.contactNames.keys.toSet(), wantedContacts);
    expect(radio.channelNames, wantedChannels);
    expect(result.isComplete, isTrue);
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('a radio with too little space tells how many it took', () async {
    radio.contactSpace = 100;
    final result = await const BackupService().restoreBackup(
      contents: _backup(),
      password: '',
      items: lists,
      connector: connector,
      appSettingsService: settings,
    );
    expect(result.contacts, (restored: 100, total: 120));
    expect(result.isComplete, isFalse);
    // The channels still get there.
    expect(radio.channelNames, wantedChannels);
  });

  test('empty lists in the file leave the radio as it is', () async {
    final contacts = connector.contacts.map((c) => c.publicKeyHex).toSet();
    final channels = connector.channels.map((c) => c.name).toList();
    final result = await const BackupService().restoreBackup(
      contents: _backup(contacts: 0, channels: 0),
      password: '',
      items: lists,
      connector: connector,
      appSettingsService: settings,
    );
    await connector.refreshContactsFromRadio();
    await connector.getChannels(force: true);
    expect(connector.contacts.map((c) => c.publicKeyHex).toSet(), contacts);
    expect(connector.channels.map((c) => c.name), channels);
    expect(result.contacts, (restored: 0, total: 0));
  });

  test('a backup holds what is on the radio, not an old app copy', () async {
    // Another app on the same radio added these.
    await const BackupService().restoreBackup(
      contents: _backup(),
      password: '',
      items: lists,
      connector: connector,
      appSettingsService: settings,
    );
    final prefix = connector.selfPublicKeyHex.substring(0, 10);
    await PrefsManager.instance.setString('contacts$prefix', '[]');
    await PrefsManager.instance.setString('channels$prefix', '[]');

    final file = jsonDecode(
      await const BackupService().createBackup(
        items: lists,
        connector: connector,
        settings: settings.settings,
        password: '',
      ),
    );
    List<Object?> list(String section) =>
        file['sections'][section]['preferences']['$section$prefix'] as List;
    expect(list('contacts'), hasLength(120));
    expect(list('channels'), hasLength(7));
  });
}
