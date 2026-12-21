import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n.dart';
import '../models/contact.dart';
import '../services/repeater_timing_tuner.dart';
import '../services/repeater_tune_link.dart';
import '../theme/mesh_theme.dart';
import '../utils/app_logger.dart';
import '../widgets/mesh_ui.dart';
import '../widgets/radio_disconnected_banner.dart';

/// Tunes a repeater's delays from the neighbours it hears, the MeshNO way.
/// The screen says what is happening in plain words and ends with a clear
/// answer; reply times, tries and routes go to the app log (tag TuneDelays).
class RepeaterTimingScreen extends StatefulWidget {
  final Contact repeater;

  /// Tests put a fake radio and clock in here.
  @visibleForTesting
  final RepeaterTuneLink Function(MeshCoreConnector, Contact)? linkFactory;
  @visibleForTesting
  final DateTime Function()? now;

  const RepeaterTimingScreen({
    super.key,
    required this.repeater,
    this.linkFactory,
    this.now,
  });

  @override
  State<RepeaterTimingScreen> createState() => _RepeaterTimingScreenState();
}

enum _Phase { ready, counting, counted, applying, applied, failed }

class _RepeaterTimingScreenState extends State<RepeaterTimingScreen> {
  static const _logTag = 'TuneDelays';

  late final RepeaterTuneLink _link;
  late final RepeaterTimingTuner _tuner;
  _Phase _phase = _Phase.ready;
  TuneCount? _count;
  TuneApplyResult? _applied;
  String? _error;

  @override
  void initState() {
    super.initState();
    final connector = context.read<MeshCoreConnector>();
    _link =
        widget.linkFactory?.call(connector, widget.repeater) ??
        ConnectorTuneLink(connector, widget.repeater);
    _tuner = RepeaterTimingTuner(
      _link,
      now: widget.now,
      log: (m) => appLogger.info('${widget.repeater.name}: $m', tag: _logTag),
    )..addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _tuner.removeListener(_changed);
    _tuner.dispose();
    final link = _link;
    if (link is ConnectorTuneLink) link.dispose();
    super.dispose();
  }

  String _failure(Object e, AppLocalizations l10n) {
    appLogger.warn('${widget.repeater.name}: stopped: $e', tag: _logTag);
    if (e is TuneTimeoutException) return l10n.timingTune_noReply;
    if (e is TuneRejectedException) {
      return l10n.timingTune_rejected(e.reply);
    }
    if (e is TuneStoppedException) return l10n.timingTune_stopped;
    return l10n.timingTune_failed;
  }

  Future<void> _start() async {
    final l10n = context.l10n;
    setState(() {
      _phase = _Phase.counting;
      _count = null;
      _applied = null;
      _error = null;
    });
    try {
      final count = await _tuner.count(DiscoveryChoice.auto);
      if (!mounted) return;
      setState(() {
        _count = count;
        _phase = _Phase.counted;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = _failure(e, l10n);
        _phase = _Phase.failed;
      });
    }
  }

  Future<void> _apply() async {
    final count = _count;
    if (count == null) return;
    final l10n = context.l10n;
    setState(() {
      _phase = _Phase.applying;
      _error = null;
    });
    try {
      final result = await _tuner.apply(count.proposed);
      if (!mounted) return;
      setState(() {
        _applied = result;
        _phase = _Phase.applied;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = _failure(e, l10n);
        _phase = _Phase.failed;
      });
    }
  }

  void _close() => Navigator.of(context).maybePop();

  String _duration(AppLocalizations l10n, Duration d) {
    final secs = (d.inMilliseconds / 1000).round();
    if (secs < 60) return l10n.timingTune_seconds('$secs');
    return l10n.timingTune_minutes('${secs ~/ 60}', '${secs % 60}');
  }

  /// Same wording as the neighbour list.
  String _ago(AppLocalizations l10n, double seconds) {
    if (seconds < 60) {
      return l10n.neighbors_durationSeconds(seconds.toStringAsFixed(1));
    }
    final m = seconds ~/ 60;
    if (m < 60) {
      return l10n.neighbors_durationMinutes(
        m,
        (seconds - 60 * m).toStringAsFixed(0),
      );
    }
    final h = m ~/ 60;
    if (h < 24) return l10n.neighbors_durationHours(h, m % 60);
    return l10n.neighbors_durationDays(h ~/ 24, h % 24);
  }

  String _value(AppLocalizations l10n, double? v) {
    if (v == null) return l10n.timingTune_unknownValue;
    return v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';
  }

  Contact? _contactFor(MeshCoreConnector connector, TuneNeighbour n) {
    for (final c in connector.allContactsUnfiltered) {
      if (c.type != advTypeRepeater) continue;
      if (c.publicKey.length < n.prefix.length) continue;
      if (listEquals(c.publicKey.sublist(0, n.prefix.length), n.prefix)) {
        return c;
      }
    }
    return null;
  }

  bool get _busy => _phase == _Phase.counting || _phase == _Phase.applying;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final connector = context.watch<MeshCoreConnector>();
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final count = _count;

    final Widget main;
    if (_busy) {
      main = _progressCard(l10n, textTheme, scheme);
    } else if (_phase == _Phase.failed) {
      main = _failedCard(l10n, textTheme, scheme, connector.isConnected);
    } else if (_phase == _Phase.applied && _applied != null) {
      main = _appliedCard(l10n, textTheme, scheme, _applied!);
    } else if (_phase == _Phase.counted && count != null) {
      main = _countedCard(l10n, textTheme, scheme, count, connector);
    } else {
      main = _readyCard(l10n, textTheme, connector.isConnected);
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.timingTune_title),
            Text(
              widget.repeater.name,
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            const RadioDisconnectedBanner(),
            const SizedBox(height: 16),
            main,
            if (count != null && count.neighbours.isNotEmpty && !_busy)
              _neighboursCard(connector, l10n, textTheme, scheme, count),
          ],
        ),
      ),
    );
  }

  Widget _readyCard(AppLocalizations l10n, TextTheme textTheme, bool ok) {
    return MeshCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.timingTune_intro, style: textTheme.bodyLarge),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: ok ? _start : null,
            child: Text(l10n.timingTune_start),
          ),
        ],
      ),
    );
  }

  String _stepText(AppLocalizations l10n) {
    if (_phase == _Phase.applying) return l10n.timingTune_stepApply;
    switch (_tuner.step) {
      case TuneStep.idle:
      case TuneStep.clock:
      case TuneStep.status:
        return l10n.timingTune_stepConnect;
      case TuneStep.discover:
      case TuneStep.quiet:
        return l10n.timingTune_stepDiscover;
      case TuneStep.table:
        return l10n.timingTune_stepTable;
      case TuneStep.current:
      case TuneStep.done:
        return l10n.timingTune_stepCurrent;
    }
  }

  Widget _progressCard(
    AppLocalizations l10n,
    TextTheme textTheme,
    ColorScheme scheme,
  ) {
    final planned = _tuner.requestsPlanned;
    final done = _tuner.requestsDone;
    final left = _tuner.remaining();
    final muted = textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return MeshCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _stepText(l10n),
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: planned > 0 ? (done / planned).clamp(0.0, 1.0) : null,
          ),
          const SizedBox(height: 8),
          Text(
            left == null
                ? l10n.timingTune_waitNote
                : l10n.timingTune_left(_duration(l10n, left)),
            style: muted,
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              onPressed: _tuner.stop,
              child: Text(l10n.timingTune_stop),
            ),
          ),
        ],
      ),
    );
  }

  Widget _answer({
    required TextTheme textTheme,
    required IconData icon,
    required Color color,
    required String title,
    required String body,
  }) {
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
                style: textTheme.headlineSmall?.copyWith(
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

  Widget _closeButton(AppLocalizations l10n, {bool primary = true}) {
    return primary
        ? FilledButton(onPressed: _close, child: Text(l10n.timingTune_close))
        : TextButton(onPressed: _close, child: Text(l10n.timingTune_close));
  }

  Widget _countedCard(
    AppLocalizations l10n,
    TextTheme textTheme,
    ColorScheme scheme,
    TuneCount count,
    MeshCoreConnector connector,
  ) {
    if (count.alreadyRight) {
      return MeshCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _answer(
              textTheme: textTheme,
              icon: Icons.check_circle,
              color: MeshPalette.signal,
              title: l10n.timingTune_okTitle,
              body: l10n.timingTune_okBody('${count.strong}'),
            ),
            const SizedBox(height: 20),
            _closeButton(l10n),
          ],
        ),
      );
    }
    final p = count.proposed;
    final rows = [
      ('txdelay', count.currentTx, p.txDelay),
      ('direct.txdelay', count.currentDirectTx, p.directTxDelay),
      ('rxdelay', count.currentRx, p.rxDelay),
    ];
    final mono = MeshTheme.mono(fontSize: 15);
    final monoBold = MeshTheme.mono(fontSize: 15, fontWeight: FontWeight.w700);
    final head = textTheme.labelMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return MeshCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _answer(
            textTheme: textTheme,
            icon: Icons.tune,
            color: scheme.primary,
            title: l10n.timingTune_changeTitle,
            body: l10n.timingTune_changeBody('${count.strong}'),
          ),
          const SizedBox(height: 16),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(2),
              1: FlexColumnWidth(1),
              2: FlexColumnWidth(1),
            },
            children: [
              TableRow(
                children: [
                  const SizedBox.shrink(),
                  Text(l10n.timingTune_now, style: head),
                  Text(l10n.timingTune_new, style: head),
                ],
              ),
              for (final (name, now, next) in rows)
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(name, style: mono),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(_value(l10n, now), style: mono),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(next, style: monoBold),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: connector.isConnected ? _apply : null,
            child: Text(l10n.timingTune_apply),
          ),
          const SizedBox(height: 4),
          _closeButton(l10n, primary: false),
        ],
      ),
    );
  }

  Widget _appliedCard(
    AppLocalizations l10n,
    TextTheme textTheme,
    ColorScheme scheme,
    TuneApplyResult applied,
  ) {
    return MeshCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          applied.verified
              ? _answer(
                  textTheme: textTheme,
                  icon: Icons.check_circle,
                  color: MeshPalette.signal,
                  title: l10n.timingTune_doneTitle,
                  body: l10n.timingTune_doneBody,
                )
              : _answer(
                  textTheme: textTheme,
                  icon: Icons.warning_amber_rounded,
                  color: scheme.error,
                  title: l10n.timingTune_mismatchTitle,
                  body: l10n.timingTune_mismatchBody(
                    '${_value(l10n, applied.tx)} / '
                    '${_value(l10n, applied.directTx)} / '
                    '${_value(l10n, applied.rx)}',
                  ),
                ),
          const SizedBox(height: 20),
          _closeButton(l10n),
        ],
      ),
    );
  }

  Widget _failedCard(
    AppLocalizations l10n,
    TextTheme textTheme,
    ColorScheme scheme,
    bool connected,
  ) {
    return MeshCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _answer(
            textTheme: textTheme,
            icon: Icons.error_outline,
            color: scheme.error,
            title: l10n.timingTune_failedTitle,
            body: _error ?? '',
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: connected ? _start : null,
            child: Text(l10n.timingTune_tryAgain),
          ),
          const SizedBox(height: 4),
          _closeButton(l10n, primary: false),
        ],
      ),
    );
  }

  Widget _neighboursCard(
    MeshCoreConnector connector,
    AppLocalizations l10n,
    TextTheme textTheme,
    ColorScheme scheme,
    TuneCount count,
  ) {
    final neighbours = [...count.neighbours]
      ..sort((a, b) {
        final aStrong = a.verdict == NeighbourVerdict.strong ? 0 : 1;
        final bStrong = b.verdict == NeighbourVerdict.strong ? 0 : 1;
        if (aStrong != bStrong) return aStrong - bStrong;
        return b.snr.compareTo(a.snr);
      });
    return MeshCard(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(
            l10n.timingTune_neighboursCount(
              '${count.strong}',
              '${count.neighbours.length}',
            ),
          ),
          subtitle: Text(
            l10n.timingTune_strongRule,
            style: textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          children: [
            for (final n in neighbours)
              _neighbourRow(connector, l10n, textTheme, scheme, n),
          ],
        ),
      ),
    );
  }

  String? _verdictText(AppLocalizations l10n, NeighbourVerdict v) {
    switch (v) {
      case NeighbourVerdict.strong:
        return null;
      case NeighbourVerdict.old:
        return l10n.timingTune_verdictOld;
      case NeighbourVerdict.weak:
        return l10n.timingTune_verdictWeak;
      case NeighbourVerdict.oldAndWeak:
        return l10n.timingTune_verdictOldWeak;
    }
  }

  Widget _neighbourRow(
    MeshCoreConnector connector,
    AppLocalizations l10n,
    TextTheme textTheme,
    ColorScheme scheme,
    TuneNeighbour n,
  ) {
    final contact = _contactFor(connector, n);
    final verdict = _verdictText(l10n, n.verdict);
    final line = l10n.timingTune_neighbourLine(
      n.snr.toStringAsFixed(1),
      _ago(l10n, n.lastHeardSecs.toDouble()),
    );
    final strong = n.verdict == NeighbourVerdict.strong;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            strong ? Icons.check_circle : Icons.remove_circle_outline,
            size: 18,
            color: strong ? MeshPalette.signal : scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contact?.name ?? n.prefixHex,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  verdict == null ? line : '$line · $verdict',
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
