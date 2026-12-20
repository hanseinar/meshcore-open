import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../services/app_settings_service.dart';

/// Keeps the screen on while [child] is shown, when the user has turned on
/// "Keep screen on in chats". Releases it when the chat closes or the setting
/// is turned off.
class KeepScreenOn extends StatefulWidget {
  final Widget child;

  const KeepScreenOn({super.key, required this.child});

  /// Turns the wake lock on or off. Tests replace it to record the calls.
  @visibleForTesting
  static Future<void> Function(bool enable) toggle = (enable) =>
      WakelockPlus.toggle(enable: enable);

  @override
  State<KeepScreenOn> createState() => _KeepScreenOnState();
}

class _KeepScreenOnState extends State<KeepScreenOn> {
  /// Chats that hold the lock now. The lock is global, and chats can be
  /// stacked (a notification opens one on top of another), so it stays on
  /// until the last holder lets go.
  static int _holders = 0;

  bool _held = false;

  void _set(bool enable) {
    if (enable == _held) return;
    _held = enable;
    final before = _holders;
    _holders += enable ? 1 : -1;
    // Only the first holder turns it on and only the last turns it off.
    if ((before == 0) == enable) {
      // A platform without wake lock support only loses the feature.
      KeepScreenOn.toggle(enable).catchError((Object _) {});
    }
  }

  @override
  Widget build(BuildContext context) {
    _set(
      context.select<AppSettingsService, bool>(
        (s) => s.settings.keepScreenOnInChats,
      ),
    );
    return widget.child;
  }

  @override
  void dispose() {
    _set(false);
    super.dispose();
  }
}
