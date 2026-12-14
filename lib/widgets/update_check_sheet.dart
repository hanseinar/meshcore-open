import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../helpers/snack_bar_builder.dart';
import '../l10n/l10n.dart';
import '../services/update_check_service.dart';
import '../theme/mesh_theme.dart';
import 'mesh_ui.dart';

/// Checks for a newer build and, when there is one, offers the download page.
Future<void> showUpdateCheckSheet(
  BuildContext context,
  UpdateRelease release, {
  Future<UpdateCheckResult> Function()? check,
}) {
  return showMeshSheet<void>(
    context,
    builder: (_) => _UpdateCheckBody(
      check: check ?? () => checkForUpdate(release),
      page: release.page,
    ),
  );
}

class _UpdateCheckBody extends StatefulWidget {
  final Future<UpdateCheckResult> Function() check;
  final Uri page;

  const _UpdateCheckBody({required this.check, required this.page});

  @override
  State<_UpdateCheckBody> createState() => _UpdateCheckBodyState();
}

class _UpdateCheckBodyState extends State<_UpdateCheckBody> {
  late Future<UpdateCheckResult> _future = _start();

  /// The error is shown by the FutureBuilder; ignore() keeps it from also
  /// counting as uncaught before the builder listens.
  Future<UpdateCheckResult> _start() => widget.check()..ignore();

  Future<void> _download() async {
    final opened = await launchUrl(
      widget.page,
      mode: LaunchMode.externalApplication,
    );
    if (!opened && mounted) {
      showDismissibleSnackBar(
        context,
        content: Text(
          context.l10n.chat_couldNotOpenLink(widget.page.toString()),
        ),
      );
    }
  }

  String _date(DateTime? at) {
    if (at == null) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(at.day)}.${two(at.month)}.${at.year} '
        '${two(at.hour)}:${two(at.minute)}';
  }

  Widget _answer(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String body,
  }) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 40, color: color),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(body, style: textTheme.bodyLarge),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: FutureBuilder<UpdateCheckResult>(
          future: _future,
          builder: (context, snapshot) {
            final children = <Widget>[];
            if (snapshot.connectionState != ConnectionState.done) {
              children.add(
                Row(
                  children: [
                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    ),
                    const SizedBox(width: 14),
                    Text(l10n.update_checking),
                  ],
                ),
              );
            } else if (snapshot.hasError || !snapshot.hasData) {
              children.addAll([
                _answer(
                  context,
                  icon: Icons.cloud_off,
                  color: scheme.error,
                  title: l10n.update_failedTitle,
                  body: l10n.update_failedBody,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => setState(() {
                    _future = _start();
                  }),
                  child: Text(l10n.update_tryAgain),
                ),
              ]);
            } else {
              final r = snapshot.data!;
              final published = _date(r.publishedAt);
              switch (r.state) {
                case UpdateState.upToDate:
                  children.add(
                    _answer(
                      context,
                      icon: Icons.check_circle,
                      color: MeshPalette.signal,
                      title: l10n.update_upToDateTitle,
                      body: l10n.update_upToDateBody('${r.installedRun}'),
                    ),
                  );
                case UpdateState.newer:
                  children.addAll([
                    _answer(
                      context,
                      icon: Icons.system_update,
                      color: scheme.primary,
                      title: l10n.update_newerTitle,
                      body: l10n.update_newerBody(
                        '${r.latestRun}',
                        published,
                        '${r.installedRun}',
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      key: const ValueKey('update_download'),
                      onPressed: _download,
                      icon: const Icon(Icons.download),
                      label: Text(l10n.update_download),
                    ),
                  ]);
                case UpdateState.localBuild:
                  children.addAll([
                    _answer(
                      context,
                      icon: Icons.info_outline,
                      color: scheme.primary,
                      title: l10n.update_localTitle,
                      body: l10n.update_localBody('${r.latestRun}', published),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      key: const ValueKey('update_download'),
                      onPressed: _download,
                      icon: const Icon(Icons.download),
                      label: Text(l10n.update_download),
                    ),
                  ]);
              }
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BottomSheetHeader(title: l10n.update_title),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
