import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../helpers/snack_bar_builder.dart';
import '../l10n/l10n.dart';
import '../services/simple_mode_service.dart';
import '../storage/simple_mode_store.dart';
import '../widgets/adaptive_app_bar_title.dart';
import '../widgets/mesh_ui.dart';

/// Advanced Mode: a new six-digit PIN for the way back from Simple Mode.
class SimpleModeChangePinScreen extends StatefulWidget {
  const SimpleModeChangePinScreen({super.key});

  @override
  State<SimpleModeChangePinScreen> createState() =>
      _SimpleModeChangePinScreenState();
}

class _SimpleModeChangePinScreenState extends State<SimpleModeChangePinScreen> {
  final TextEditingController _pin = TextEditingController();
  final TextEditingController _repeat = TextEditingController();
  bool _show = false;

  @override
  void dispose() {
    _pin.dispose();
    _repeat.dispose();
    super.dispose();
  }

  bool get _valid =>
      SimpleModeStore.isValidPin(_pin.text) && _pin.text == _repeat.text;

  Future<void> _save() async {
    if (!_valid) return;
    final message = context.l10n.simpleMode_pinSaved;
    await context.read<SimpleModeService>().changePin(_pin.text);
    if (!mounted) return;
    showDismissibleSnackBar(context, content: Text(message));
    Navigator.of(context).pop();
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String? error,
    required bool autofocus,
  }) {
    final l10n = context.l10n;
    return TextField(
      controller: controller,
      autofocus: autofocus,
      obscureText: !_show,
      autocorrect: false,
      enableSuggestions: false,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(6),
      ],
      decoration: InputDecoration(
        labelText: label,
        errorText: error,
        suffixIcon: IconButton(
          tooltip: _show ? l10n.login_hidePassword : l10n.login_showPassword,
          icon: Icon(
            _show ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          ),
          onPressed: () => setState(() => _show = !_show),
        ),
      ),
      onChanged: (_) => setState(() {}),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pin = _pin.text;
    final repeat = _repeat.text;
    final pinError = pin.length == 6 || pin.isEmpty
        ? null
        : l10n.simpleMode_pinInvalid;
    final repeatError = repeat.length == 6 && repeat != pin
        ? l10n.simpleMode_pinMismatch
        : null;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: AdaptiveAppBarTitle(l10n.simpleMode_changePin),
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        children: [
          MeshInfoCard(l10n.simpleMode_pinRule),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: _field(
              controller: _pin,
              label: l10n.simpleMode_newPin,
              error: pinError,
              autofocus: true,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: _field(
              controller: _repeat,
              label: l10n.simpleMode_repeatPin,
              error: repeatError,
              autofocus: false,
            ),
          ),
        ],
      ),
      // The Scaffold leaves this bar behind the keyboard; lift it above.
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton(
            onPressed: _valid ? _save : null,
            child: Text(l10n.common_save),
          ),
        ),
      ),
    );
  }
}
