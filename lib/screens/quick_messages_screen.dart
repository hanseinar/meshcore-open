import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../helpers/snack_bar_builder.dart';
import '../l10n/l10n.dart';
import '../services/app_settings_service.dart';
import '../widgets/adaptive_app_bar_title.dart';
import '../widgets/empty_state.dart';
import '../widgets/mesh_ui.dart';

/// Longest quick message, in characters. Kept well under the shortest
/// message limit, so an inserted text always leaves room to send.
const int kQuickMessageMaxLength = 100;

/// App Settings → Messaging → Quick messages: the texts the composer's
/// "Quick message" action can insert. Saved shortly after typing stops, on
/// add, remove and undo, and when the page closes (app-only).
class QuickMessagesScreen extends StatefulWidget {
  const QuickMessagesScreen({super.key});

  @override
  State<QuickMessagesScreen> createState() => _QuickMessagesScreenState();
}

class _QuickMessagesScreenState extends State<QuickMessagesScreen> {
  final List<_Row> _rows = [];

  /// Removed rows, kept for Undo and disposed with the page.
  final List<_Row> _removed = [];
  int _nextId = 0;
  late final AppSettingsService _settings;
  Timer? _saveTimer;

  @override
  void initState() {
    super.initState();
    _settings = context.read<AppSettingsService>();
    for (final text
        in _settings.settings.quickMessages) {
      _rows.add(_Row(_nextId++, text));
    }
  }

  @override
  void dispose() {
    if (_saveTimer?.isActive ?? false) {
      // Settings listeners rebuild widgets, which is not allowed while the
      // tree is being torn down, so the last save runs just after.
      final texts = [for (final row in _rows) row.controller.text];
      final settings = _settings;
      scheduleMicrotask(() => settings.setQuickMessages(texts));
    }
    _saveTimer?.cancel();
    for (final row in [..._rows, ..._removed]) {
      row.dispose();
    }
    super.dispose();
  }

  void _save() {
    _saveTimer?.cancel();
    _settings.setQuickMessages([for (final row in _rows) row.controller.text]);
  }

  /// Saves once typing pauses, instead of writing settings on every key.
  void _saveSoon() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 600), _save);
  }

  void _add() {
    setState(() => _rows.add(_Row(_nextId++, '')));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _rows.isNotEmpty) _rows.last.focusNode.requestFocus();
    });
  }

  void _remove(_Row row) {
    final index = _rows.indexOf(row);
    if (index < 0) return;
    setState(() => _rows.removeAt(index));
    _removed.add(row);
    _save();
    final l10n = context.l10n;
    showDismissibleSnackBar(
      context,
      content: Text(l10n.quickMessages_removed),
      persist: false,
      action: SnackBarAction(
        label: l10n.common_undo,
        onPressed: () {
          if (!mounted || !_removed.remove(row)) return;
          setState(() => _rows.insert(index.clamp(0, _rows.length), row));
          _save();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: AdaptiveAppBarTitle(l10n.quickMessages_title)),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('quick_messages_add'),
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: Text(l10n.quickMessages_add),
      ),
      body: SafeArea(
        top: false,
        child: _rows.isEmpty
            ? EmptyState(
                icon: Icons.bolt_outlined,
                title: l10n.quickMessages_emptyTitle,
                subtitle: l10n.quickMessages_emptySubtitle,
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(0, 8, 0, 96),
                children: [
                  SectionHeader(
                    l10n.quickMessages_title,
                    description: l10n.quickMessages_description,
                  ),
                  MeshCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (final (i, row) in _rows.indexed) ...[
                          if (i > 0) const Divider(height: 1, indent: 16),
                          Padding(
                            key: ValueKey(row.id),
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              16,
                              8,
                              4,
                              8,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: row.controller,
                                    focusNode: row.focusNode,
                                    maxLength: kQuickMessageMaxLength,
                                    minLines: 1,
                                    maxLines: 3,
                                    textCapitalization:
                                        TextCapitalization.sentences,
                                    decoration: InputDecoration(
                                      hintText: l10n.quickMessages_hint,
                                    ),
                                    onChanged: (_) => _saveSoon(),
                                  ),
                                ),
                                IconButton(
                                  tooltip: l10n.quickMessages_remove,
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => _remove(row),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _Row {
  final int id;
  final TextEditingController controller;
  final FocusNode focusNode = FocusNode();

  _Row(this.id, String text) : controller = TextEditingController(text: text);

  void dispose() {
    controller.dispose();
    focusNode.dispose();
  }
}
