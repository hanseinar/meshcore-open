import 'dart:async';

import 'package:flutter/foundation.dart';

import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart';
import '../models/channel.dart';
import '../models/contact.dart';
import '../storage/simple_mode_store.dart';

/// One received message in the Simple Mode inbox.
class SimpleInboxEntry {
  /// Set for a direct message.
  final Contact? contact;

  /// Set for a group chat message.
  final Channel? channel;

  /// Who wrote it: the contact, or the sender's name in a group chat.
  final String sender;
  final String text;
  final DateTime time;

  /// Not read yet when the inbox was built.
  final bool isNew;

  /// Stable id for list keys.
  final String id;

  const SimpleInboxEntry({
    this.contact,
    this.channel,
    required this.sender,
    required this.text,
    required this.time,
    required this.isNew,
    required this.id,
  });
}

/// Simple Mode: a small set of screens for children and new users, on the
/// same radio connection as the rest of the app.
///
/// Advanced Mode is the app as it was, behind a PIN that only guards against
/// mistakes. New installs start in Simple Mode once first-time setup is done;
/// installs that already had a radio stay in Advanced Mode.
class SimpleModeService extends ChangeNotifier {
  SimpleModeService({SimpleModeStore? store})
    : _store = store ?? SimpleModeStore();

  final SimpleModeStore _store;

  /// Text size steps on the Simple Mode settings page.
  static const List<double> textScales = [1.0, 1.2, 1.4];

  bool _simple = false;
  bool _setupDone = true;
  String _pin = SimpleModeStore.defaultPin;
  int _textSize = 0;
  String _radioKey = '';
  SimpleModeRadioConfig _config = const SimpleModeRadioConfig();
  MeshCoreConnector? _connector;

  int _setupStep = 0;

  /// First-time setup step, kept while the app runs so setup resumes after
  /// the radio is connected (connecting replaces the whole screen stack).
  int get setupStep => _setupStep;

  void setSetupStep(int value) {
    if (value == _setupStep) return;
    _setupStep = value;
    notifyListeners();
  }

  /// Reads the saved state. [existingInstall] is true when the app already
  /// knew a radio before this version: such installs stay in Advanced Mode
  /// and skip first-time setup.
  void load({required bool existingInstall}) {
    _setupDone = _store.loadSetupDone();
    final savedMode = _store.loadSimpleMode();
    if (!_setupDone && existingInstall) {
      _setupDone = true;
      _simple = false;
      unawaited(_store.saveSetupDone(true));
      unawaited(_store.saveSimpleMode(false));
    } else {
      _simple = savedMode ?? !_setupDone;
    }
    _pin = _store.loadPin();
    _textSize = _store.loadTextSize().clamp(0, textScales.length - 1);
  }

  /// Follows the connected (or last) radio, whose lists are shown.
  void attachConnector(MeshCoreConnector connector) {
    _connector?.removeListener(_onConnectorChanged);
    _connector = connector;
    connector.addListener(_onConnectorChanged);
    _reloadRadio(connector.storageKeyHex, notify: false);
  }

  void _onConnectorChanged() {
    final key = _connector?.storageKeyHex ?? '';
    if (key != _radioKey) _reloadRadio(key, notify: true);
  }

  void _reloadRadio(String key, {required bool notify}) {
    _radioKey = key;
    _config = _store.loadRadio(key);
    if (notify) notifyListeners();
  }

  @override
  void dispose() {
    _connector?.removeListener(_onConnectorChanged);
    super.dispose();
  }

  /// The app shows the Simple Mode screens.
  bool get isSimple => _setupDone && _simple;

  /// First-time setup has not been finished.
  bool get needsSetup => !_setupDone;

  SimpleModeRadioConfig get config => _config;

  /// A radio is known, so lists can be saved for it.
  bool get hasRadio => _radioKey.length >= 10;

  int get textSize => _textSize;

  double get textScale => textScales[_textSize];

  bool get isDefaultPin => _pin == SimpleModeStore.defaultPin;

  Future<void> setSimple(bool value) async {
    if (_simple == value && _setupDone) return;
    _simple = value;
    _setupDone = true;
    notifyListeners();
    await _store.saveSetupDone(true);
    await _store.saveSimpleMode(value);
  }

  /// Ends first-time setup in Simple Mode ([simple] true) or Advanced Mode.
  Future<void> completeSetup({required bool simple}) async {
    _setupStep = 0;
    await setSimple(simple);
  }

  bool checkPin(String pin) => pin == _pin;

  Future<void> changePin(String pin) async {
    if (!SimpleModeStore.isValidPin(pin)) {
      throw ArgumentError.value(pin, 'pin', 'must be six digits');
    }
    _pin = pin;
    notifyListeners();
    await _store.savePin(pin);
  }

  /// Puts the PIN back to [SimpleModeStore.defaultPin].
  Future<void> resetPin() async {
    _pin = SimpleModeStore.defaultPin;
    notifyListeners();
    await _store.resetPin();
  }

  Future<void> setTextSize(int value) async {
    final clamped = value.clamp(0, textScales.length - 1);
    if (clamped == _textSize) return;
    _textSize = clamped;
    notifyListeners();
    await _store.saveTextSize(clamped);
  }

  Future<void> _saveConfig(SimpleModeRadioConfig config) async {
    _config = config;
    notifyListeners();
    await _store.saveRadio(_radioKey, config);
  }

  Future<void> setContactAllowed(String keyHex, bool allowed) {
    final keys = Set<String>.of(_config.contactKeys);
    if (allowed) {
      keys.add(keyHex);
    } else {
      keys.remove(keyHex);
    }
    return _saveConfig(_config.copyWith(contactKeys: keys));
  }

  Future<void> setContactsAllowed(Iterable<String> keysHex, bool allowed) {
    final keys = Set<String>.of(_config.contactKeys);
    if (allowed) {
      keys.addAll(keysHex);
    } else {
      keys.removeAll(keysHex);
    }
    return _saveConfig(_config.copyWith(contactKeys: keys));
  }

  Future<void> setChannelAllowed(String channelId, bool allowed) {
    final ids = Set<String>.of(_config.channelIds);
    if (allowed) {
      ids.add(channelId);
    } else {
      ids.remove(channelId);
    }
    return _saveConfig(_config.copyWith(channelIds: ids));
  }

  Future<void> setChannelsAllowed(Iterable<String> channelIds, bool allowed) {
    final ids = Set<String>.of(_config.channelIds);
    if (allowed) {
      ids.addAll(channelIds);
    } else {
      ids.removeAll(channelIds);
    }
    return _saveConfig(_config.copyWith(channelIds: ids));
  }

  Future<void> setFreeSearch(bool value) =>
      _saveConfig(_config.copyWith(freeSearch: value));

  Future<void> setShowUnknown(bool value) =>
      _saveConfig(_config.copyWith(showUnknown: value));

  // ── What Simple Mode shows ────────────────────────────────────────────

  /// People only: no repeaters, room servers or sensors.
  static bool isPerson(Contact contact) => contact.type == advTypeChat;

  /// Group chats that can be picked: set up and with a stable id.
  static bool isPickableChannel(Channel channel) =>
      !channel.isEmpty && channel.storageId != null;

  bool isContactAllowed(Contact contact) =>
      isPerson(contact) && _config.contactKeys.contains(contact.publicKeyHex);

  bool isChannelAllowed(Channel channel) =>
      isPickableChannel(channel) &&
      _config.channelIds.contains(channel.storageId);

  /// Direct messages from [contact] appear in the inbox.
  bool showsContact(Contact contact) =>
      isContactAllowed(contact) || (_config.showUnknown && isPerson(contact));

  /// People the user can write to, by name.
  List<Contact> allowedContacts(MeshCoreConnector connector) {
    final list = connector.contacts.where(isContactAllowed).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return list;
  }

  /// Group chats the user can read and write in, in the radio's order.
  List<Channel> allowedChannels(MeshCoreConnector connector) =>
      connector.channels.where(isChannelAllowed).toList();

  /// Whether a message notification may show. Outside Simple Mode always.
  bool allowsContactNotification(
    MeshCoreConnector connector,
    String contactKeyHex,
  ) {
    if (!isSimple) return true;
    final contact = connector.getContactByPubKeyHex(contactKeyHex);
    return contact != null && showsContact(contact);
  }

  bool allowsChannelNotification(MeshCoreConnector connector, int index) {
    if (!isSimple) return true;
    for (final channel in connector.channels) {
      if (channel.index == index) return isChannelAllowed(channel);
    }
    return false;
  }

  /// Unread messages that Simple Mode shows.
  int unreadCount(MeshCoreConnector connector) {
    var total = 0;
    for (final contact in connector.contacts) {
      if (showsContact(contact)) {
        total += connector.getUnreadCountForContact(contact);
      }
    }
    for (final channel in allowedChannels(connector)) {
      total += connector.getUnreadCountForChannel(channel);
    }
    return total;
  }

  /// Received messages that Simple Mode shows, newest first.
  List<SimpleInboxEntry> inbox(MeshCoreConnector connector, {int limit = 50}) {
    final entries = <SimpleInboxEntry>[];
    for (final contact in connector.contacts) {
      if (!showsContact(contact)) continue;
      final incoming = connector
          .getMessages(contact)
          .where((m) => !m.isOutgoing && !m.isCli && m.text.trim().isNotEmpty)
          .toList();
      final unread = connector.getUnreadCountForContact(contact);
      for (var i = 0; i < incoming.length; i++) {
        final message = incoming[i];
        entries.add(
          SimpleInboxEntry(
            contact: contact,
            sender: contact.name,
            text: message.text,
            time: message.timestamp,
            isNew: i >= incoming.length - unread,
            id: 'c:${contact.publicKeyHex}:${message.messageId}',
          ),
        );
      }
    }
    for (final channel in allowedChannels(connector)) {
      final incoming = connector
          .getChannelMessages(channel)
          .where(
            (m) => !m.isOutgoing && !m.isFiltered && m.text.trim().isNotEmpty,
          )
          .toList();
      final unread = connector.getUnreadCountForChannel(channel);
      for (var i = 0; i < incoming.length; i++) {
        final message = incoming[i];
        entries.add(
          SimpleInboxEntry(
            channel: channel,
            sender: message.senderName,
            text: message.text,
            time: message.timestamp,
            isNew: i >= incoming.length - unread,
            id: 'g:${channel.storageId}:${message.messageId}',
          ),
        );
      }
    }
    entries.sort((a, b) => b.time.compareTo(a.time));
    return entries.length > limit ? entries.sublist(0, limit) : entries;
  }

  /// Marks everything the inbox shows as read.
  void markInboxRead(MeshCoreConnector connector) {
    for (final contact in connector.contacts) {
      if (showsContact(contact) &&
          connector.getUnreadCountForContact(contact) > 0) {
        connector.markContactRead(contact.publicKeyHex);
      }
    }
    for (final channel in allowedChannels(connector)) {
      if (connector.getUnreadCountForChannel(channel) > 0) {
        connector.markChannelRead(channel.index);
      }
    }
  }
}
