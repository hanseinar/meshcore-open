import '../models/message.dart';

/// Recognises repeated copies of the same incoming direct message.
///
/// A sender that gets no ACK sends the message again. MeshCore Open keeps the
/// sender timestamp on its own retries, but other clients and firmwares (for
/// example Wadamesh on a T-Deck) stamp each attempt anew, so the copies arrive
/// with different timestamps, sometimes after a reply in between.
///
/// A copy counts as a repeat when the same sender sent the same text and
///  - an earlier copy has exactly the same sender timestamp, or
///  - the previous copy arrived within [window] of this one, by both the local
///    receive clock and the sender clock.
///
/// The window slides: each copy that arrives inside it extends it, so a run of
/// retries a minute apart is caught however long it gets. The trade-off is
/// that the same text sent on purpose twice within [window] is shown once.
class DirectMessageDedup {
  DirectMessageDedup({
    this.window = const Duration(minutes: 3),
    this.historyLookback = 50,
  });

  final Duration window;

  /// How many recent messages of the conversation to compare against.
  final int historyLookback;

  final Map<String, _Seen> _lastSeen = {};

  /// True when [incoming] repeats a message already shown. Records the copy
  /// either way, so the next one is compared against it.
  bool isRepeat(Message incoming, List<Message> history, {DateTime? now}) {
    if (incoming.isOutgoing) return false;
    final text = incoming.text.trim();
    if (text.isEmpty) return false;
    final at = now ?? DateTime.now();
    final key = _key(incoming, text);

    var repeat = false;
    final seen = _lastSeen[key];
    if (seen != null && _close(seen.receivedAt, at, seen.sentAt, incoming)) {
      repeat = true;
    }

    if (!repeat) {
      final start = history.length > historyLookback
          ? history.length - historyLookback
          : 0;
      for (var i = history.length - 1; i >= start; i--) {
        final m = history[i];
        if (m.isOutgoing || m.text.trim() != text) continue;
        if (_key(m, text) != key) continue;
        if (m.timestamp.millisecondsSinceEpoch ==
                incoming.timestamp.millisecondsSinceEpoch ||
            _close(m.receivedAt, at, m.timestamp, incoming)) {
          repeat = true;
          break;
        }
      }
    }

    _lastSeen[key] = _Seen(receivedAt: at, sentAt: incoming.timestamp);
    _prune(at);
    return repeat;
  }

  bool _close(
    DateTime previousReceivedAt,
    DateTime now,
    DateTime previousSentAt,
    Message incoming,
  ) {
    final local = now.difference(previousReceivedAt).abs();
    final sender = incoming.timestamp.difference(previousSentAt).abs();
    return local <= window && sender <= window;
  }

  void _prune(DateTime now) {
    if (_lastSeen.length < 200) return;
    _lastSeen.removeWhere(
      (_, seen) => now.difference(seen.receivedAt).abs() > window,
    );
  }

  /// Room-server posts all come from the room, so the author prefix is part
  /// of who sent the text.
  static String _key(Message m, String text) {
    final author = m.fourByteRoomContactKey
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${m.senderKeyHex}|$author|$text';
  }

  /// Forgets the copies seen from [senderKeyHex], for example when that
  /// conversation is cleared, so the same text is shown again.
  void forget(String senderKeyHex) =>
      _lastSeen.removeWhere((key, _) => key.startsWith('$senderKeyHex|'));

  /// Forgets everything, for example on a radio switch.
  void clear() => _lastSeen.clear();
}

class _Seen {
  const _Seen({required this.receivedAt, required this.sentAt});

  final DateTime receivedAt;
  final DateTime sentAt;
}
