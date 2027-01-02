import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../l10n/l10n.dart';
import '../services/simple_mode_service.dart';
import '../theme/mesh_theme.dart';
import 'mesh_ui.dart';

/// Shared building blocks for the Simple Mode screens: large text, large
/// targets, words instead of icons alone.
///
/// Sizes come from the theme's type scale: headings `headlineSmall` w700,
/// message text and buttons `titleLarge`, meta text `titleMedium` (16, the
/// smallest size in Simple Mode). The Simple Mode text size multiplies the
/// system text scale on these screens only.
class SimpleText {
  SimpleText._();

  static TextStyle heading(BuildContext context) => Theme.of(
    context,
  ).textTheme.headlineSmall!.copyWith(fontWeight: FontWeight.w700);

  static TextStyle body(BuildContext context) =>
      Theme.of(context).textTheme.titleLarge!.copyWith(height: 1.35);

  static TextStyle label(BuildContext context) => Theme.of(
    context,
  ).textTheme.titleLarge!.copyWith(fontWeight: FontWeight.w700);

  static TextStyle meta(BuildContext context) {
    final theme = Theme.of(context);
    return theme.textTheme.titleMedium!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w400,
    );
  }
}

/// Applies the Simple Mode text size on top of the system text scale.
class SimpleTextScale extends StatelessWidget {
  final Widget child;

  const SimpleTextScale({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final factor = context.select<SimpleModeService, double>(
      (service) => service.textScale,
    );
    final media = MediaQuery.of(context);
    final system = media.textScaler.scale(1);
    return MediaQuery(
      data: media.copyWith(textScaler: TextScaler.linear(system * factor)),
      child: child,
    );
  }
}

/// A Simple Mode page: optional large Back button, heading, a scrolling
/// body and an optional button pinned at the bottom, above the keyboard.
class SimpleModePage extends StatelessWidget {
  final String? title;

  /// Small line above the title, such as "Step 1 of 2".
  final String? overline;
  final bool showBack;

  /// Label of the back button; Back when null.
  final String? backLabel;
  final List<Widget> children;
  final Widget? bottom;
  final EdgeInsetsGeometry padding;
  final ScrollController? controller;

  const SimpleModePage({
    super.key,
    this.title,
    this.overline,
    this.showBack = true,
    this.backLabel,
    required this.children,
    this.bottom,
    this.padding = const EdgeInsets.fromLTRB(16, 0, 16, 24),
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return SimpleTextScale(
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            controller: controller,
            padding: padding,
            children: [
              if (showBack)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SimpleBackButton(label: backLabel),
                )
              else
                const SizedBox(height: 16),
              if (overline != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
                  child: Text(overline!, style: SimpleText.meta(context)),
                ),
              if (title != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 4, 16),
                  child: Semantics(
                    header: true,
                    child: Text(title!, style: SimpleText.heading(context)),
                  ),
                ),
              ...children,
            ],
          ),
        ),
        bottomNavigationBar: bottom == null
            ? null
            // The Scaffold leaves this bar behind the keyboard; lift it above.
            : Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: SafeArea(
                  top: false,
                  minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: bottom!,
                ),
              ),
      ),
    );
  }
}

/// Large Back button at the top of a Simple Mode page.
class SimpleBackButton extends StatelessWidget {
  final String? label;

  const SimpleBackButton({super.key, this.label});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      style: TextButton.styleFrom(
        minimumSize: const Size(56, 56),
        textStyle: SimpleText.label(context),
      ),
      icon: const Icon(Icons.arrow_back, size: 28),
      label: Text(label ?? context.l10n.simpleMode_back),
      onPressed: () => Navigator.of(context).maybePop(),
    );
  }
}

/// Full-width pill button for the main action of a Simple Mode page.
class SimplePrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool outlined;

  const SimplePrimaryButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(64, 64)),
      textStyle: WidgetStatePropertyAll(SimpleText.label(context)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
    );
    final text = Text(label, textAlign: TextAlign.center);
    if (outlined) {
      return icon == null
          ? OutlinedButton(style: style, onPressed: onPressed, child: text)
          : OutlinedButton.icon(
              style: style,
              onPressed: onPressed,
              icon: Icon(icon, size: 28),
              label: text,
            );
    }
    return icon == null
        ? FilledButton(style: style, onPressed: onPressed, child: text)
        : FilledButton.icon(
            style: style,
            onPressed: onPressed,
            icon: Icon(icon, size: 28),
            label: text,
          );
  }
}

/// One of the two big buttons on the Simple Mode start screen.
class SimpleBigButton extends StatelessWidget {
  final IconData icon;
  final String label;

  /// Extra line under the label, such as "2 new".
  final String? badge;
  final bool filled;
  final VoidCallback onTap;

  const SimpleBigButton({
    super.key,
    required this.icon,
    required this.label,
    this.badge,
    this.filled = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = filled ? scheme.onPrimary : scheme.onSurface;
    final iconColor = filled ? scheme.onPrimary : scheme.primary;
    return Material(
      color: filled ? scheme.primary : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MeshRadii.xl),
        side: filled
            ? BorderSide.none
            : BorderSide(color: scheme.outlineVariant, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 150),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 64, color: iconColor),
                const SizedBox(height: 12),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    fontWeight: FontWeight.w700,
                    color: foreground,
                  ),
                ),
                if (badge != null) ...[
                  const SizedBox(height: 12),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.error,
                      borderRadius: BorderRadius.circular(MeshRadii.pill),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: Text(
                        badge!,
                        style: SimpleText.label(
                          context,
                        ).copyWith(color: scheme.onError),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The line at the top of the start screen that says whether the radio is
/// connected, in words and with an icon.
class SimpleConnectionBanner extends StatelessWidget {
  const SimpleConnectionBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final connector = context.watch<MeshCoreConnector>();
    final connected = connector.isConnected;
    final silent = connector.isRadioSilent;
    final name = connector.selfName ?? connector.lastRadioName;
    final accent = connected && !silent
        ? readableAccent(MeshPalette.signal, scheme.surfaceContainerLow)
        : scheme.tertiary;
    return Semantics(
      liveRegion: true,
      child: Container(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(MeshRadii.md),
          border: Border.all(color: accent, width: 2),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            if (silent)
              Icon(Icons.warning_amber_rounded, size: 32, color: accent)
            else if (connected)
              Icon(Icons.check_circle_outline, size: 32, color: accent)
            else
              SizedBox.square(
                dimension: 28,
                child: CircularProgressIndicator(strokeWidth: 3, color: accent),
              ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    silent
                        ? l10n.radios_noAnswer
                        : connected
                        ? l10n.simpleMode_connected
                        : l10n.simpleMode_connecting,
                    style: SimpleText.label(context),
                  ),
                  if (name != null && name.isNotEmpty)
                    Text(name, style: SimpleText.meta(context)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Status of a sent message in words, with an icon that is never the only
/// signal.
class SimpleStatusLine extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const SimpleStatusLine({
    super.key,
    required this.icon,
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 24, color: color),
        const SizedBox(width: 8),
        Flexible(child: Text(text, style: SimpleText.label(context))),
      ],
    );
  }
}

/// "14:32" today, "Yesterday", else a short date.
String simpleTimeLabel(BuildContext context, DateTime time) {
  final now = DateTime.now();
  final local = time.toLocal();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(local.year, local.month, local.day);
  final material = MaterialLocalizations.of(context);
  if (day == today) {
    return material.formatTimeOfDay(
      TimeOfDay.fromDateTime(local),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
  }
  if (today.difference(day).inDays == 1) {
    return context.l10n.simpleMode_yesterday;
  }
  return material.formatShortMonthDay(local);
}
