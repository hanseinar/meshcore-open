import 'dart:async';

import 'package:flutter/foundation.dart';

/// Result of sending one part.
enum PartOutcome {
  /// Sent, and for direct messages confirmed delivered.
  delivered,

  /// Handed to the radio; channels have no delivery confirmation.
  sent,

  /// Not delivered after the retries, or the send failed.
  failed,
}

enum MultipartState { sending, waiting, done, failed, cancelled }

@immutable
class MultipartProgress {
  const MultipartProgress({
    required this.total,
    required this.current,
    required this.state,
    required this.remainingText,
  });

  /// Number of parts.
  final int total;

  /// One-based number of the part being sent, or the last one handled.
  final int current;

  final MultipartState state;

  /// The text of the parts that were not sent, joined, without numbers.
  /// Empty unless the run stopped early.
  final String remainingText;

  bool get isActive =>
      state == MultipartState.sending || state == MultipartState.waiting;
}

/// Sends the parts of a long message one at a time, per conversation.
///
/// The next part goes out only when the previous one is handled (delivered
/// for a direct message, accepted by the radio for a channel) and at least
/// [minGap] after the previous one was sent, so parts arrive in order and do
/// not crowd the channel. A run lives here, not in a screen, so it goes on
/// when the chat is closed and shows again when it is opened.
class MultipartSendService {
  MultipartSendService._();

  static final MultipartSendService instance = MultipartSendService._();

  /// Shortest time between two parts. Long enough for the repeats of the
  /// previous part to die down over several hops before the next goes out.
  static const Duration minGap = Duration(seconds: 40);

  /// Longest wait for one part's outcome before it counts as failed.
  static const Duration partTimeout = Duration(minutes: 5);

  /// Most parts in one channel message.
  static const int maxChannelParts = 5;

  /// Most parts in one direct message.
  static const int maxDirectParts = 10;

  final Map<String, ValueNotifier<MultipartProgress?>> _progress = {};
  final Set<String> _cancelled = {};

  /// Progress for [conversationKey]; null when no run has been made.
  ValueNotifier<MultipartProgress?> progressFor(String conversationKey) =>
      _progress.putIfAbsent(conversationKey, () => ValueNotifier(null));

  bool isActive(String conversationKey) =>
      _progress[conversationKey]?.value?.isActive ?? false;

  /// Stops after the part being sent now. Parts not yet sent stay unsent.
  void cancel(String conversationKey) {
    if (isActive(conversationKey)) _cancelled.add(conversationKey);
  }

  /// Clears a finished run's banner.
  void dismiss(String conversationKey) {
    final notifier = _progress[conversationKey];
    if (notifier == null || (notifier.value?.isActive ?? false)) return;
    notifier.value = null;
  }

  /// Sends [parts] in order through [sendPart]. [chunks] are the same parts
  /// without numbers, used to give back what was not sent.
  ///
  /// [clock] and [delay] are for tests.
  Future<MultipartProgress> run({
    required String conversationKey,
    required List<String> parts,
    required List<String> chunks,
    required Future<PartOutcome> Function(String part, int index) sendPart,
    Duration gap = minGap,
    DateTime Function()? clock,
    Future<void> Function(Duration)? delay,
  }) async {
    assert(parts.length == chunks.length);
    final now = clock ?? DateTime.now;
    final wait = delay ?? (d) => Future<void>.delayed(d);
    final notifier = progressFor(conversationKey);
    _cancelled.remove(conversationKey);

    MultipartProgress set(int current, MultipartState state, [int? stopAt]) {
      final remaining = stopAt == null
          ? ''
          : chunks.sublist(stopAt).join(' ').trim();
      final p = MultipartProgress(
        total: parts.length,
        current: current,
        state: state,
        remainingText: remaining,
      );
      notifier.value = p;
      return p;
    }

    DateTime? lastSentAt;
    for (var i = 0; i < parts.length; i++) {
      if (_cancelled.remove(conversationKey)) {
        return set(i, MultipartState.cancelled, i);
      }
      if (lastSentAt != null) {
        final elapsed = now().difference(lastSentAt);
        if (elapsed < gap) {
          set(i, MultipartState.waiting);
          await wait(gap - elapsed);
          if (_cancelled.remove(conversationKey)) {
            return set(i, MultipartState.cancelled, i);
          }
        }
      }
      set(i + 1, MultipartState.sending);
      lastSentAt = now();
      PartOutcome outcome;
      try {
        outcome = await sendPart(parts[i], i);
      } catch (e) {
        debugPrint('Multipart send: part ${i + 1} failed: $e');
        outcome = PartOutcome.failed;
      }
      if (outcome == PartOutcome.failed) {
        return set(i + 1, MultipartState.failed, i);
      }
    }
    _cancelled.remove(conversationKey);
    return set(parts.length, MultipartState.done);
  }
}
