import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../services/simple_mode_service.dart';
import '../../utils/main_navigation.dart';
import '../../widgets/simple_mode_ui.dart';
import '../simple_mode_setup_screen.dart';
import 'simple_forgot_pin_screen.dart';

/// The PIN in front of Advanced Mode. It only guards against mistakes; the
/// way out when it is forgotten is [SimpleForgotPinScreen].
///
/// The right code switches the app to Advanced Mode and opens the Simple
/// Mode settings there.
class SimplePinScreen extends StatefulWidget {
  const SimplePinScreen({super.key});

  @override
  State<SimplePinScreen> createState() => _SimplePinScreenState();
}

class _SimplePinScreenState extends State<SimplePinScreen> {
  static const int _length = 6;
  String _code = '';
  bool _wrong = false;

  Future<void> _press(String digit) async {
    if (_code.length >= _length) return;
    final code = _code + digit;
    setState(() {
      _code = code;
      _wrong = false;
    });
    if (code.length < _length) return;
    final service = context.read<SimpleModeService>();
    if (!service.checkPin(code)) {
      HapticFeedback.heavyImpact();
      setState(() {
        _code = '';
        _wrong = true;
      });
      return;
    }
    await service.setSimple(false);
    if (!mounted) return;
    final navigator = Navigator.of(context);
    showMainHome(context);
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => const SimpleModeSetupScreen()),
    );
  }

  void _delete() {
    if (_code.isEmpty) return;
    setState(() => _code = _code.substring(0, _code.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return SimpleModePage(
      backLabel: l10n.common_cancel,
      title: l10n.simpleMode_pinTitle,
      children: [
        Text(l10n.simpleMode_pinText, style: SimpleText.body(context)),
        const SizedBox(height: 24),
        Semantics(
          label: l10n.simpleMode_pinDigits(_code.length),
          liveRegion: true,
          child: ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _length; i++)
                  Container(
                    width: 22,
                    height: 22,
                    margin: const EdgeInsets.symmetric(horizontal: 7),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < _code.length ? scheme.primary : null,
                      border: Border.all(color: scheme.primary, width: 2),
                    ),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: 56,
          child: Center(
            child: _wrong
                ? Semantics(
                    liveRegion: true,
                    child: Text(
                      l10n.simpleMode_pinWrong,
                      textAlign: TextAlign.center,
                      style: SimpleText.label(
                        context,
                      ).copyWith(color: scheme.error),
                    ),
                  )
                : null,
          ),
        ),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: _Keypad(onDigit: _press, onDelete: _delete),
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 56),
              textStyle: SimpleText.label(
                context,
              ).copyWith(decoration: TextDecoration.underline),
            ),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const SimpleForgotPinScreen(),
              ),
            ),
            child: Text(l10n.simpleMode_forgotPin),
          ),
        ),
      ],
    );
  }
}

class _Keypad extends StatelessWidget {
  final ValueChanged<String> onDigit;
  final VoidCallback onDelete;

  const _Keypad({required this.onDigit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget key(String digit) => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(64, 64),
            textStyle: SimpleText.heading(context),
          ),
          onPressed: () => onDigit(digit),
          child: Text(digit),
        ),
      ),
    );
    return Column(
      children: [
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Row(children: [for (final digit in row) key(digit)]),
        Row(
          children: [
            const Expanded(child: SizedBox()),
            key('0'),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: IconButton(
                  constraints: const BoxConstraints(
                    minWidth: 64,
                    minHeight: 64,
                  ),
                  iconSize: 32,
                  tooltip: l10n.simpleMode_pinDelete,
                  onPressed: onDelete,
                  icon: const Icon(Icons.backspace_outlined),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
