import 'package:flutter/material.dart';

import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart';
import '../screens/channel_chat_screen.dart';
import '../screens/chat_screen.dart';
import '../screens/main_home.dart';
import '../screens/simple_mode/simple_conversation_screen.dart';
import '../screens/simple_mode/simple_inbox_screen.dart';
import 'notification_service.dart';
import 'simple_mode_service.dart';

/// Opens the conversation behind a tapped message notification instead of
/// leaving the user on whatever screen they last had open.
///
/// Only acts while a radio is connected: chats need its contacts/channels, and
/// a cold start goes through the scanner anyway, so a stale tap is dropped.
class NotificationNavigator {
  final GlobalKey<NavigatorState> navigatorKey;
  final MeshCoreConnector connector;
  final NotificationService notifications;

  /// In Simple Mode a tap opens the Simple Mode conversation (or inbox)
  /// instead of a chat.
  final SimpleModeService? simpleMode;

  NotificationNavigator({
    required this.navigatorKey,
    required this.connector,
    required this.notifications,
    this.simpleMode,
  });

  void attach() {
    notifications.pendingTap.addListener(_handleTap);
    _handleTap();
  }

  void dispose() {
    notifications.pendingTap.removeListener(_handleTap);
  }

  void _handleTap() {
    final payload = notifications.pendingTap.value;
    if (payload == null) return;
    notifications.pendingTap.value = null;
    final navigator = navigatorKey.currentState;
    // Offline the last radio's saved chats still open (read-only).
    if (navigator == null || !connector.hasRadioData) return;

    final sep = payload.indexOf(':');
    if (sep <= 0) return;

    final simple = simpleMode;
    if (simple != null && (simple.isSimple || simple.needsSetup)) {
      if (simple.isSimple) _openInSimpleMode(simple, navigator, payload, sep);
      return;
    }
    final kind = payload.substring(0, sep);
    final value = payload.substring(sep + 1);

    if (kind == 'message') {
      if (connector.activeContactKey == value) return;
      final contact = connector.getContactByPubKeyHex(value);
      if (contact == null ||
          (contact.type != advTypeChat && contact.type != advTypeRoom)) {
        return;
      }
      final unread = connector.getUnreadCountForContactKey(value);
      connector.markContactRead(value);
      navigator.push(
        MaterialPageRoute(
          builder: (_) =>
              ChatScreen(contact: contact, initialUnreadCount: unread),
        ),
      );
    } else if (kind == 'channel') {
      final index = int.tryParse(value);
      if (index == null || connector.activeChannelIndex == index) return;
      final channel = connector.channels
          .where((c) => c.index == index)
          .firstOrNull;
      if (channel == null) return;
      final unread = connector.getUnreadCountForChannelIndex(index);
      connector.markChannelRead(index);
      navigator.push(
        MaterialPageRoute(
          builder: (_) =>
              ChannelChatScreen(channel: channel, initialUnreadCount: unread),
        ),
      );
    }
  }

  /// Start screen, then the conversation the notification is about when
  /// Simple Mode shows it, else the inbox.
  void _openInSimpleMode(
    SimpleModeService simple,
    NavigatorState navigator,
    String payload,
    int sep,
  ) {
    final kind = payload.substring(0, sep);
    final value = payload.substring(sep + 1);
    Widget page = const SimpleInboxScreen();
    if (kind == 'message') {
      final contact = connector.getContactByPubKeyHex(value);
      if (contact != null && simple.showsContact(contact)) {
        page = SimpleConversationScreen(contact: contact);
      }
    } else if (kind == 'channel') {
      final index = int.tryParse(value);
      final channel = connector.channels
          .where((c) => c.index == index)
          .firstOrNull;
      if (channel != null && simple.isChannelAllowed(channel)) {
        page = SimpleConversationScreen(channel: channel);
      }
    }
    navigator.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const MainHome()),
      (_) => false,
    );
    navigator.push(MaterialPageRoute<void>(builder: (_) => page));
  }
}
