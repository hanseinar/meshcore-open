import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../connector/meshcore_connector.dart';
import '../../connector/meshcore_protocol.dart';
import '../../l10n/l10n.dart';
import '../../models/channel.dart';
import '../../models/contact.dart';
import '../../widgets/simple_mode_ui.dart';
import 'simple_conversation_screen.dart';

/// Write, step 2 of 2, or Reply in a conversation: a large text field and
/// Send. Sends to one contact or one group chat, then shows the
/// conversation with the message status.
class SimpleWriteScreen extends StatefulWidget {
  final Contact? contact;
  final Channel? channel;

  /// Shows "Step 2 of 2"; off when the page is opened from Reply.
  final bool showStep;

  /// Opened from a conversation: Send goes back to it. Otherwise Send opens
  /// the conversation on top of the start screen.
  final bool fromConversation;

  const SimpleWriteScreen({
    super.key,
    this.contact,
    this.channel,
    this.showStep = true,
    this.fromConversation = false,
  }) : assert((contact == null) != (channel == null));

  @override
  State<SimpleWriteScreen> createState() => _SimpleWriteScreenState();
}

class _SimpleWriteScreenState extends State<SimpleWriteScreen> {
  final TextEditingController _text = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  int _maxBytes(MeshCoreConnector connector) => widget.contact != null
      ? maxContactMessageBytes()
      : maxChannelMessageBytes(connector.selfName);

  Future<void> _send() async {
    final connector = context.read<MeshCoreConnector>();
    final text = _text.text.trim();
    if (text.isEmpty || !connector.isConnected) return;
    setState(() => _sending = true);
    final contact = widget.contact;
    final channel = widget.channel;
    if (contact != null) {
      await connector.sendMessage(contact, text);
    } else if (channel != null) {
      try {
        await connector.sendChannelMessage(channel, text);
      } catch (_) {
        // The conversation shows it as not sent, with a way to try again.
      }
    }
    if (!mounted) return;
    final navigator = Navigator.of(context);
    if (widget.fromConversation) {
      navigator.pop();
      return;
    }
    // Start screen, then the conversation: Back from it goes home.
    navigator.popUntil((route) => route.isFirst);
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) =>
            SimpleConversationScreen(contact: contact, channel: channel),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final connector = context.watch<MeshCoreConnector>();
    final name = widget.contact?.name ?? widget.channel!.name;
    final maxBytes = _maxBytes(connector);
    final bytes = utf8.encode(_text.text.trim()).length;
    final tooLong = bytes > maxBytes;
    final showCount = bytes > maxBytes * 0.7;
    final canSend =
        !_sending &&
        !tooLong &&
        _text.text.trim().isNotEmpty &&
        connector.isConnected;
    return SimpleModePage(
      overline: widget.showStep ? l10n.simpleMode_stepOf(2, 2) : null,
      title: l10n.simpleMode_writeTo(name),
      bottom: SimplePrimaryButton(
        label: l10n.simpleMode_send,
        icon: Icons.send,
        onPressed: canSend ? _send : null,
      ),
      children: [
        TextField(
          controller: _text,
          autofocus: true,
          minLines: 4,
          maxLines: 8,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          style: SimpleText.body(context),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: l10n.simpleMode_yourMessage,
            alignLabelWithHint: true,
            errorText: tooLong ? l10n.simpleMode_tooLong : null,
            counterText: showCount ? '$bytes / $maxBytes' : '',
            counterStyle: SimpleText.meta(
              context,
            ).copyWith(color: tooLong ? scheme.error : null),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          connector.isConnected
              ? l10n.simpleMode_shortHint
              : l10n.simpleMode_cannotSend,
          style: SimpleText.meta(context),
        ),
        if (_sending)
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }
}
