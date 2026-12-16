import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/message.dart';
import '../services/multipart_send_service.dart';

/// Sends one direct-message part and waits until it is delivered or failed.
///
/// [messages] lists the conversation; the part is the outgoing message that
/// was not in it before [send]. [changes] fires when a status may have
/// changed (the connector).
Future<PartOutcome> sendDirectPartAndWait({
  required List<Message> Function() messages,
  required Future<void> Function() send,
  required Listenable changes,
  Duration timeout = MultipartSendService.partTimeout,
}) async {
  final before = {
    for (final m in messages())
      if (m.isOutgoing) m.messageId,
  };
  await send();

  String? id;
  PartOutcome? outcomeNow() {
    final list = messages();
    Message? part;
    if (id != null) {
      for (final m in list) {
        if (m.messageId == id) part = m;
      }
    } else {
      for (var i = list.length - 1; i >= 0; i--) {
        final m = list[i];
        if (m.isOutgoing && !before.contains(m.messageId)) {
          part = m;
          id = m.messageId;
          break;
        }
      }
    }
    if (part == null) return null;
    return switch (part.status) {
      MessageStatus.delivered => PartOutcome.delivered,
      MessageStatus.failed => PartOutcome.failed,
      _ => null,
    };
  }

  final first = outcomeNow();
  if (first != null) return first;

  final done = Completer<PartOutcome>();
  void check() {
    final outcome = outcomeNow();
    if (outcome != null && !done.isCompleted) done.complete(outcome);
  }

  changes.addListener(check);
  try {
    return await done.future.timeout(
      timeout,
      onTimeout: () => PartOutcome.failed,
    );
  } finally {
    changes.removeListener(check);
  }
}
