import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../services/multipart_send_service.dart';

/// Progress of a long message being sent in parts, shown above the composer.
///
/// While parts go out it shows which one and a Stop button. When a run stops
/// early it offers to put the unsent text back in the message field.
class MultipartSendBanner extends StatelessWidget {
  const MultipartSendBanner({
    super.key,
    required this.conversationKey,
    required this.onPutBack,
    this.direct = false,
  });

  final String conversationKey;

  /// Gets the text of the parts that were not sent.
  final ValueChanged<String> onPutBack;

  /// Direct messages wait for delivery; the text says so.
  final bool direct;

  @override
  Widget build(BuildContext context) {
    final service = MultipartSendService.instance;
    return ValueListenableBuilder<MultipartProgress?>(
      valueListenable: service.progressFor(conversationKey),
      builder: (context, progress, _) {
        if (progress == null) return const SizedBox.shrink();
        final l10n = context.l10n;
        final scheme = Theme.of(context).colorScheme;
        final failed =
            progress.state == MultipartState.failed ||
            progress.state == MultipartState.cancelled;
        final text = switch (progress.state) {
          MultipartState.sending =>
            direct
                ? l10n.multipart_sendingDirect(progress.current, progress.total)
                : l10n.multipart_sending(progress.current, progress.total),
          MultipartState.waiting => l10n.multipart_waiting(
            progress.current + 1,
            progress.total,
            ((progress.waitLeft?.inMilliseconds ?? 0) / 1000).ceil(),
          ),
          MultipartState.done => l10n.multipart_done(progress.total),
          MultipartState.failed => l10n.multipart_failed(
            progress.current,
            progress.total,
          ),
          MultipartState.cancelled => l10n.multipart_cancelled(
            progress.total - progress.current,
          ),
        };
        final handled = switch (progress.state) {
          MultipartState.sending => progress.current - 1,
          MultipartState.done => progress.total,
          _ => progress.current,
        };
        return Material(
          key: const ValueKey('multipart_send_banner'),
          color: failed ? scheme.errorContainer : scheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        text,
                        style: TextStyle(
                          color: failed
                              ? scheme.onErrorContainer
                              : scheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                    if (progress.isActive)
                      TextButton(
                        key: const ValueKey('multipart_cancel'),
                        onPressed: () => service.cancel(conversationKey),
                        child: Text(l10n.multipart_cancel),
                      )
                    else ...[
                      if (progress.remainingText.isNotEmpty)
                        Tooltip(
                          message: l10n.multipart_putBackTooltip,
                          child: TextButton(
                            key: const ValueKey('multipart_put_back'),
                            onPressed: () {
                              onPutBack(progress.remainingText);
                              service.dismiss(conversationKey);
                            },
                            child: Text(l10n.multipart_putBack),
                          ),
                        ),
                      IconButton(
                        key: const ValueKey('multipart_dismiss'),
                        tooltip: l10n.common_close,
                        icon: const Icon(Icons.close),
                        onPressed: () => service.dismiss(conversationKey),
                      ),
                    ],
                  ],
                ),
                if (progress.isActive)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, right: 12),
                    child: LinearProgressIndicator(
                      value: progress.total == 0
                          ? null
                          : handled / progress.total,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
