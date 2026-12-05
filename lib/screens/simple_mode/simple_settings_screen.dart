import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../services/simple_mode_service.dart';
import '../../theme/mesh_theme.dart';
import '../../widgets/simple_mode_ui.dart';
import 'simple_pin_screen.dart';

/// Simple Mode settings: only the text size, and the way into Advanced Mode
/// behind the PIN.
class SimpleSettingsScreen extends StatelessWidget {
  const SimpleSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final service = context.watch<SimpleModeService>();
    final labels = [
      l10n.simpleMode_textSizeLarge,
      l10n.simpleMode_textSizeLarger,
      l10n.simpleMode_textSizeLargest,
    ];
    return SimpleModePage(
      title: l10n.common_settings,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
          child: Semantics(
            header: true,
            child: Text(
              l10n.simpleMode_textSize,
              style: SimpleText.label(context),
            ),
          ),
        ),
        RadioGroup<int>(
          groupValue: service.textSize,
          onChanged: (value) {
            if (value != null) service.setTextSize(value);
          },
          child: Column(
            children: [
              for (var i = 0; i < labels.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _SizeOption(
                    index: i,
                    label: labels[i],
                    selected: service.textSize == i,
                  ),
                ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.only(top: 6),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(MeshRadii.lg),
            border: Border.all(color: scheme.outlineVariant, width: 2),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.simpleMode_textPreviewLabel,
                style: SimpleText.meta(context),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.simpleMode_textPreview,
                style: SimpleText.body(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        Material(
          color: scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(MeshRadii.lg),
            side: BorderSide(color: scheme.outlineVariant, width: 2),
          ),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            minTileHeight: 80,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 8,
            ),
            leading: const Icon(Icons.lock_outline, size: 28),
            title: Text(
              l10n.simpleMode_advanced,
              style: SimpleText.label(context),
            ),
            subtitle: Text(
              l10n.simpleMode_advancedSubtitle,
              style: SimpleText.meta(context),
            ),
            trailing: const Icon(Icons.chevron_right, size: 28),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SimplePinScreen()),
            ),
          ),
        ),
      ],
    );
  }
}

class _SizeOption extends StatelessWidget {
  final int index;
  final String label;
  final bool selected;

  const _SizeOption({
    required this.index,
    required this.label,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = SimpleText.label(context);
    final size = (base.fontSize ?? 22) * SimpleModeService.textScales[index];
    return Material(
      color: selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MeshRadii.lg),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
          width: selected ? 3 : 2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: RadioListTile<int>(
        value: index,
        minTileHeight: 68,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        title: Text(
          label,
          style: base.copyWith(
            fontSize: size,
            color: selected ? scheme.onPrimaryContainer : null,
          ),
        ),
      ),
    );
  }
}
