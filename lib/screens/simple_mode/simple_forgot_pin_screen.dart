import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../helpers/snack_bar_builder.dart';
import '../../l10n/l10n.dart';
import '../../services/simple_mode_service.dart';
import '../../theme/mesh_theme.dart';
import '../../widgets/simple_mode_ui.dart';

/// The way out when the PIN is forgotten: hold a button for 10 seconds and
/// the PIN is 123456 again. Nothing else changes.
class SimpleForgotPinScreen extends StatefulWidget {
  const SimpleForgotPinScreen({super.key});

  /// How long the button must be held.
  static const Duration holdTime = Duration(seconds: 10);

  @override
  State<SimpleForgotPinScreen> createState() => _SimpleForgotPinScreenState();
}

class _SimpleForgotPinScreenState extends State<SimpleForgotPinScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hold = AnimationController(
    vsync: this,
    duration: SimpleForgotPinScreen.holdTime,
  )..addStatusListener(_onStatus);

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  Future<void> _onStatus(AnimationStatus status) async {
    if (status != AnimationStatus.completed) return;
    HapticFeedback.heavyImpact();
    final message = context.l10n.simpleMode_pinReset;
    final messenger = ScaffoldMessenger.maybeOf(context);
    await context.read<SimpleModeService>().resetPin();
    if (!mounted) return;
    Navigator.of(context).pop();
    if (messenger != null && messenger.mounted) {
      showDismissibleSnackBar(messenger.context, content: Text(message));
    }
  }

  void _start() {
    if (_hold.isCompleted) return;
    _hold.forward(from: 0);
  }

  void _stop() {
    if (_hold.isCompleted) return;
    _hold.reset();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return SimpleModePage(
      title: l10n.simpleMode_forgotPin,
      children: [
        Text(l10n.simpleMode_forgotText, style: SimpleText.body(context)),
        const SizedBox(height: 12),
        Text(l10n.simpleMode_forgotHold, style: SimpleText.body(context)),
        const SizedBox(height: 32),
        Center(
          child: Listener(
            onPointerDown: (_) => _start(),
            onPointerUp: (_) => _stop(),
            onPointerCancel: (_) => _stop(),
            child: AnimatedBuilder(
              animation: _hold,
              builder: (context, _) {
                final seconds = (_hold.value * 10).floor();
                return Semantics(
                  button: true,
                  label: l10n.simpleMode_holdButton,
                  value: l10n.simpleMode_holdSeconds(seconds),
                  child: SizedBox.square(
                    dimension: 200,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(
                          child: CircularProgressIndicator(
                            value: _hold.value,
                            strokeWidth: 10,
                            backgroundColor: scheme.surfaceContainerHigh,
                          ),
                        ),
                        Container(
                          width: 176,
                          height: 176,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: scheme.surfaceContainerLow,
                          ),
                          alignment: Alignment.center,
                          child: ExcludeSemantics(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  l10n.simpleMode_holdButton,
                                  style: SimpleText.label(context),
                                ),
                                Text(
                                  l10n.simpleMode_holdSeconds(seconds),
                                  style: SimpleText.meta(context),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 32),
        Container(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(MeshRadii.lg),
            border: Border.all(color: scheme.outlineVariant, width: 2),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: scheme.onSurfaceVariant),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.simpleMode_forgotNote,
                  style: SimpleText.meta(context),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
