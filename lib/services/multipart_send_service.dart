import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_settings.dart';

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
    this.waitLeft,
  });

  /// While waiting: time left before the next part goes out.
  final Duration? waitLeft;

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
/// for a direct message, accepted by the radio for a channel), and then only
/// after [minGap] more, so parts arrive in order and do
/// not crowd the channel. A run lives here, not in a screen, so it goes on
/// when the chat is closed and shows again when it is opened.
class MultipartSendService {
  MultipartSendService._();

  static final MultipartSendService instance = MultipartSendService._();

  static const Duration _tick = Duration(seconds: 1);

  /// Default time between two parts, counted from when the previous one
  /// was accepted by the radio (channels) or delivered (direct messages).
  /// Screens pass the user's setting (`AppSettings.multipartGapSeconds`).
  static const Duration minGap = Duration(
    seconds: AppSettings.defaultMultipartGapSeconds,
  );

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

    MultipartProgress set(
      int current,
      MultipartState state, [
      int? stopAt,
      Duration? waitLeft,
    ]) {
      final remaining = stopAt == null
          ? ''
          : chunks.sublist(stopAt).join(' ').trim();
      final p = MultipartProgress(
        total: parts.length,
        current: current,
        state: state,
        remainingText: remaining,
        waitLeft: waitLeft,
      );
      notifier.value = p;
      return p;
    }

    // The gap counts from when the previous part was handled (accepted by
    // the radio, or delivered), not from when it was handed over: handing
    // over can itself take seconds.
    DateTime? lastDoneAt;
    for (var i = 0; i < parts.length; i++) {
      if (_cancelled.remove(conversationKey)) {
        return set(i, MultipartState.cancelled, i);
      }
      if (lastDoneAt != null) {
        // Count down in steps of at most a second, so the banner can show
        // how long is left.
        while (true) {
          final left = gap - now().difference(lastDoneAt);
          if (left <= Duration.zero) break;
          set(i, MultipartState.waiting, null, left);
          await wait(left < _tick ? left : _tick);
          if (_cancelled.remove(conversationKey)) {
            return set(i, MultipartState.cancelled, i);
          }
        }
      }
      set(i + 1, MultipartState.sending);
      final startedAt = now();
      PartOutcome outcome;
      try {
        outcome = await sendPart(parts[i], i);
      } catch (e) {
        debugPrint('Multipart send: part ${i + 1} failed: $e');
        outcome = PartOutcome.failed;
      }
      lastDoneAt = now();
      debugPrint(
        'Multipart send: part ${i + 1}/${parts.length} $outcome, '
        'handed over at $startedAt, done at $lastDoneAt',
      );
      if (outcome == PartOutcome.failed) {
        return set(i + 1, MultipartState.failed, i);
      }
    }
    _cancelled.remove(conversationKey);
    return set(parts.length, MultipartState.done);
  }
}
