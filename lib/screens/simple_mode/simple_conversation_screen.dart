import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../connector/meshcore_connector.dart';
import '../../l10n/l10n.dart';
import '../../models/channel.dart';
import '../../models/channel_message.dart';
import '../../models/contact.dart';
import '../../models/message.dart';
import '../../theme/mesh_theme.dart';
import '../../widgets/mesh_ui.dart';
import '../../widgets/simple_mode_ui.dart';
import 'simple_write_screen.dart';

/// One conversation with a contact or group chat: sent and received
/// messages in order, oldest at the top and the newest just above the
/// buttons, the status of what was sent in words (Sending, Sent, Delivered,
/// Did not arrive), Reply and Done. Group chats have no delivery receipt, so
/// they stop at Sent. Opened from the inbox, a notification, or after Send.
class SimpleConversationScreen extends StatefulWidget {
  final Contact? contact;
  final Channel? channel;

  const SimpleConversationScreen({super.key, this.contact, this.channel})
    : assert((contact == null) != (channel == null));

  @override
  State<SimpleConversationScreen> createState() =>
      _SimpleConversationScreenState();
}

class _Bubble {
  final String text;
  final bool outgoing;
  final DateTime time;
  final String? sender;
  final _Status? status;
  final String id;

  const _Bubble({
    required this.text,
    required this.outgoing,
    required this.time,
    this.sender,
    this.status,
    required this.id,
  });
}

enum _Status { sending, sent, delivered, failed }

class _SimpleConversationScreenState extends State<SimpleConversationScreen> {
  static const int _shown = 40;
  late final MeshCoreConnector _connector;
  final ScrollController _scroll = ScrollController();
  int _lastCount = -1;

  @override
  void initState() {
    super.initState();
    _connector = context.read<MeshCoreConnector>();
    final contact = widget.contact;
    if (contact != null) {
      _connector.setActiveContact(contact.publicKeyHex);
    } else {
      _connector.setActiveChannel(widget.channel!.index);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    if (widget.contact != null) {
      if (_connector.activeContactKey == widget.contact!.publicKeyHex) {
        _connector.setActiveContact(null);
      }
    } else if (_connector.activeChannelIndex == widget.channel!.index) {
      _connector.setActiveChannel(null);
    }
    super.dispose();
  }

  List<_Bubble> _bubbles(MeshCoreConnector connector) {
    final contact = widget.contact;
    if (contact != null) {
      final messages = connector
          .getMessages(contact)
          .where((m) => !m.isCli && m.text.trim().isNotEmpty)
          .toList();
      final recent = messages.length > _shown
          ? messages.sublist(messages.length - _shown)
          : messages;
      return [
        for (final m in recent)
          _Bubble(
            text: m.text,
            outgoing: m.isOutgoing,
            time: m.timestamp,
            status: m.isOutgoing ? _contactStatus(m.status) : null,
            id: m.messageId,
          ),
      ];
    }
    final messages = connector
        .getChannelMessages(widget.channel!)
        .where((m) => !m.isFiltered && m.text.trim().isNotEmpty)
        .toList();
    final recent = messages.length > _shown
        ? messages.sublist(messages.length - _shown)
        : messages;
    return [
      for (final m in recent)
        _Bubble(
          text: m.text,
          outgoing: m.isOutgoing,
          time: m.timestamp,
          sender: m.isOutgoing ? null : m.senderName,
          status: m.isOutgoing ? _channelStatus(m.status) : null,
          id: m.messageId,
        ),
    ];
  }

  static _Status _contactStatus(MessageStatus status) => switch (status) {
    MessageStatus.pending => _Status.sending,
    MessageStatus.sent => _Status.sent,
    MessageStatus.delivered => _Status.delivered,
    MessageStatus.failed => _Status.failed,
  };

  static _Status _channelStatus(ChannelMessageStatus status) =>
      switch (status) {
        ChannelMessageStatus.pending => _Status.sending,
        ChannelMessageStatus.sent => _Status.sent,
        ChannelMessageStatus.failed => _Status.failed,
      };

  /// Messages being sent again, so a second tap does not send another copy.
  final Set<String> _retrying = {};

  /// Sends a failed message again in place of the failed one, so the thread
  /// keeps one bubble per message.
  Future<void> _tryAgain(String messageId) async {
    if (!_retrying.add(messageId)) return;
    try {
      final contact = widget.contact;
      if (contact != null) {
        final failed = _connector
            .getMessages(contact)
            .where((m) => m.messageId == messageId)
            .firstOrNull;
        if (failed != null) await _connector.resendMessage(contact, failed);
      } else {
        final channel = widget.channel!;
        final failed = _connector
            .getChannelMessages(channel)
            .where((m) => m.messageId == messageId)
            .firstOrNull;
        if (failed != null && _connector.isConnected) {
          await _connector.deleteChannelMessage(failed);
          await _connector.resendChannelMessage(channel, failed);
        }
      }
    } finally {
      _retrying.remove(messageId);
    }
  }

  /// Keeps the newest message in view when the page opens and when a
  /// message arrives or is sent.
  void _scrollToNewest(int count) {
    if (count == _lastCount) return;
    _lastCount = count;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  void _reply() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SimpleWriteScreen(
          contact: widget.contact,
          channel: widget.channel,
          showStep: false,
          fromConversation: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final connector = context.watch<MeshCoreConnector>();
    final bubbles = _bubbles(connector);
    _scrollToNewest(bubbles.length);
    final title =
        widget.contact?.name ??
        l10n.simpleMode_groupLabel(widget.channel!.name);
    return SimpleModePage(
      title: title,
      controller: _scroll,
      bottom: Row(
        children: [
          Expanded(
            child: SimplePrimaryButton(
              label: l10n.common_done,
              outlined: true,
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SimplePrimaryButton(
              label: l10n.simpleMode_reply,
              icon: Icons.reply,
              onPressed: _reply,
            ),
          ),
        ],
      ),
      children: [
        _Legend(isGroup: widget.channel != null),
        const SizedBox(height: 16),
        for (final bubble in bubbles)
          Padding(
            key: ValueKey(bubble.id),
            padding: const EdgeInsets.only(bottom: 12),
            child: _BubbleView(
              bubble: bubble,
              canRetry: connector.isConnected,
              onTryAgain: () => unawaited(_tryAgain(bubble.id)),
            ),
          ),
      ],
    );
  }
}

class _BubbleView extends StatelessWidget {
  final _Bubble bubble;
  final bool canRetry;
  final VoidCallback onTryAgain;

  const _BubbleView({
    required this.bubble,
    required this.canRetry,
    required this.onTryAgain,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final outgoing = bubble.outgoing;
    final background = outgoing
        ? scheme.primaryContainer
        : scheme.surfaceContainerLow;
    final foreground = outgoing ? scheme.onPrimaryContainer : scheme.onSurface;
    return Align(
      alignment: outgoing
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: FractionallySizedBox(
        widthFactor: 0.85,
        alignment: outgoing
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: Container(
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(MeshRadii.lg),
            border: Border.all(
              color: outgoing ? scheme.primary : scheme.outlineVariant,
              width: 2,
            ),
          ),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (bubble.sender != null)
                Text(
                  bubble.sender!,
                  style: SimpleText.meta(
                    context,
                  ).copyWith(fontWeight: FontWeight.w700),
                ),
              Text(
                bubble.text,
                style: SimpleText.body(context).copyWith(color: foreground),
              ),
              const SizedBox(height: 4),
              Text(
                simpleTimeLabel(context, bubble.time),
                style: SimpleText.meta(
                  context,
                ).copyWith(color: outgoing ? foreground : null),
              ),
              if (bubble.status != null) ...[
                const SizedBox(height: 6),
                _statusLine(context, bubble.status!, background),
                if (bubble.status == _Status.failed && canRetry) ...[
                  const SizedBox(height: 8),
                  SimplePrimaryButton(
                    label: l10n.simpleMode_tryAgain,
                    icon: Icons.refresh,
                    outlined: true,
                    onPressed: onTryAgain,
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusLine(BuildContext context, _Status status, Color background) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return switch (status) {
      _Status.sending => SimpleStatusLine(
        icon: Icons.schedule,
        color: scheme.onSurfaceVariant,
        text: l10n.simpleMode_statusSending,
      ),
      _Status.sent => SimpleStatusLine(
        icon: Icons.check,
        color: readableAccent(scheme.primary, background, minContrast: 3),
        text: l10n.simpleMode_statusSent,
      ),
      _Status.delivered => SimpleStatusLine(
        icon: Icons.done_all,
        color: readableAccent(MeshPalette.signal, background, minContrast: 3),
        text: l10n.simpleMode_statusDelivered,
      ),
      _Status.failed => SimpleStatusLine(
        icon: Icons.error_outline,
        color: scheme.error,
        text: l10n.simpleMode_statusFailed,
      ),
    };
  }
}

/// "What the words mean", folded away at the top so the messages and the
/// newest one stay in view.
class _Legend extends StatelessWidget {
  final bool isGroup;

  const _Legend({required this.isGroup});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    Widget row(IconData icon, Color color, String text) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 24, color: color),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: SimpleText.meta(context))),
        ],
      ),
    );
    final background = scheme.surfaceContainerLow;
    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MeshRadii.lg),
        side: BorderSide(color: scheme.outlineVariant, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          minTileHeight: 56,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          leading: Icon(Icons.help_outline, color: scheme.onSurfaceVariant),
          title: Text(
            l10n.simpleMode_legendTitle,
            style: SimpleText.meta(
              context,
            ).copyWith(color: scheme.onSurface, fontWeight: FontWeight.w700),
          ),
          children: [
            row(
              Icons.schedule,
              scheme.onSurfaceVariant,
              l10n.simpleMode_legendSending,
            ),
            row(
              Icons.check,
              readableAccent(scheme.primary, background, minContrast: 3),
              l10n.simpleMode_legendSent,
            ),
            if (!isGroup)
              row(
                Icons.done_all,
                readableAccent(MeshPalette.signal, background, minContrast: 3),
                l10n.simpleMode_legendDelivered,
              ),
            row(
              Icons.error_outline,
              scheme.error,
              l10n.simpleMode_legendFailed,
            ),
            if (isGroup)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  l10n.simpleMode_legendGroup,
                  style: SimpleText.meta(context),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
