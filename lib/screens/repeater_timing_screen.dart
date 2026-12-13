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
import '../widgets/mesh_ui.dart';
import '../widgets/radio_disconnected_banner.dart';

/// Tunes a repeater's delays from the neighbours it hears, the MeshNO way.
/// Shows what to expect of reply times before and during the run, since a
/// repeater several hops away answers slowly.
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
  late final RepeaterTuneLink _link;
  late final RepeaterTimingTuner _tuner;
  DiscoveryChoice _choice = DiscoveryChoice.auto;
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
    _tuner = RepeaterTimingTuner(_link, now: widget.now)..addListener(_changed);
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
    if (e is TuneTimeoutException) return l10n.timingTune_noReply(e.request);
    if (e is TuneRejectedException) {
      return l10n.timingTune_rejected(e.request, e.reply);
    }
    if (e is TuneStoppedException) return l10n.timingTune_stopped;
    return e.toString();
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
      final count = await _tuner.count(_choice);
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

  String _values(AppLocalizations l10n, double? tx, double? dtx, double? rx) =>
      '${_value(l10n, tx)} / ${_value(l10n, dtx)} / ${_value(l10n, rx)}';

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
    final connected = connector.isConnected;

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
            MeshCard(
              margin: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.timingTune_intro),
                  const SizedBox(height: 8),
                  Text(
                    l10n.timingTune_weekHint,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (_count != null)
              ..._resultCards(connector, l10n, textTheme, scheme, _count!),
            SectionHeader(l10n.timingTune_timesTitle),
            _timesCard(l10n, textTheme, scheme),
            if (_phase == _Phase.ready || _phase == _Phase.failed) ...[
              SectionHeader(l10n.timingTune_discoveryTitle),
              _discoveryCard(l10n, textTheme, scheme),
            ],
            if (_busy) _progressCard(l10n, textTheme, scheme),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: ErrorRetryCard(message: _error!),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: _actions(l10n, connected),
            ),
          ],
        ),
      ),
    );
  }

  Widget _timesCard(
    AppLocalizations l10n,
    TextTheme textTheme,
    ColorScheme scheme,
  ) {
    final hops = _link.hops;
    final route = hops < 0
        ? l10n.timingTune_routeFlood
        : l10n.timingTune_routeHops('$hops');
    final waitSecs = (_link.timeoutMs(flood: false) / 1000).ceil();
    final floodSecs = (_link.timeoutMs(flood: true) / 1000).ceil();
    final typical = _tuner.typicalReply;
    final left = _tuner.remaining();
    final muted = textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    return MeshCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.timingTune_route(route)),
          const SizedBox(height: 6),
          Text(l10n.timingTune_waitPerRequest('$waitSecs', '$floodSecs')),
          const SizedBox(height: 6),
          Text(
            l10n.timingTune_requestCount(
              '${countRequests(discoveryRounds: 0)}',
              '${countRequests(discoveryRounds: discoveryMinRounds)}',
              '${countRequests(discoveryRounds: discoveryMaxRounds)}',
            ),
          ),
          const SizedBox(height: 6),
          Text(l10n.timingTune_quietTime),
          const SizedBox(height: 6),
          Text(l10n.timingTune_hopsNote, style: muted),
          if (typical != null) ...[
            const SizedBox(height: 10),
            Text(
              _busy && left != null
                  ? l10n.timingTune_measured(
                      _duration(l10n, typical),
                      _duration(l10n, left),
                    )
                  : l10n.timingTune_measuredOnly(_duration(l10n, typical)),
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _discoveryCard(
    AppLocalizations l10n,
    TextTheme textTheme,
    ColorScheme scheme,
  ) {
    final muted = textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    return MeshCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.timingTune_discoveryHelp),
          const SizedBox(height: 10),
          SegmentedButton<DiscoveryChoice>(
            segments: [
              ButtonSegment(
                value: DiscoveryChoice.auto,
                label: Text(l10n.timingTune_discoveryAuto),
              ),
              ButtonSegment(
                value: DiscoveryChoice.on,
                label: Text(l10n.timingTune_discoveryOn),
              ),
              ButtonSegment(
                value: DiscoveryChoice.off,
                label: Text(l10n.timingTune_discoveryOff),
              ),
            ],
            selected: {_choice},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _choice = s.first),
          ),
          const SizedBox(height: 8),
          if (_choice == DiscoveryChoice.auto)
            Text(l10n.timingTune_discoveryAutoHelp, style: muted),
          Text(l10n.timingTune_discoveryForcedNote, style: muted),
        ],
      ),
    );
  }

  String _stepText(AppLocalizations l10n) {
    if (_phase == _Phase.applying) return l10n.timingTune_stepApply;
    switch (_tuner.step) {
      case TuneStep.clock:
        return l10n.timingTune_stepClock;
      case TuneStep.status:
        return l10n.timingTune_stepStatus;
      case TuneStep.discover:
        return l10n.timingTune_stepDiscover('${_tuner.round}');
      case TuneStep.quiet:
        return l10n.timingTune_stepQuiet('${_tuner.quietLeftSecs}');
      case TuneStep.table:
        return l10n.timingTune_stepTable;
      case TuneStep.current:
        return l10n.timingTune_stepCurrent;
      case TuneStep.idle:
      case TuneStep.done:
        return l10n.timingTune_stepClock;
    }
  }

  Widget _progressCard(
    AppLocalizations l10n,
    TextTheme textTheme,
    ColorScheme scheme,
  ) {
    final planned = _tuner.requestsPlanned;
    final done = _tuner.requestsDone;
    final muted = textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    return MeshCard(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _stepText(l10n),
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: planned > 0 ? (done / planned).clamp(0.0, 1.0) : null,
          ),
          const SizedBox(height: 8),
          Text(l10n.timingTune_requests('$done', '$planned'), style: muted),
          if (_tuner.attempt > 1)
            Text(
              _tuner.flooding
                  ? l10n.timingTune_tryFlood('${_tuner.attempt}')
                  : l10n.timingTune_try('${_tuner.attempt}'),
              style: muted,
            ),
        ],
      ),
    );
  }

  String _clockText(AppLocalizations l10n) {
    switch (_tuner.clock) {
      case TuneClock.set:
        return l10n.timingTune_clockSet;
      case TuneClock.ahead:
        return l10n.timingTune_clockAhead;
      case TuneClock.error:
        return l10n.timingTune_clockError;
      case TuneClock.noAnswer:
      case TuneClock.unknown:
        return l10n.timingTune_clockNoAnswer;
    }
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

  List<Widget> _resultCards(
    MeshCoreConnector connector,
    AppLocalizations l10n,
    TextTheme textTheme,
    ColorScheme scheme,
    TuneCount count,
  ) {
    final muted = textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    final p = count.proposed;
    final neighbours = [...count.neighbours]
      ..sort((a, b) {
        final aStrong = a.verdict == NeighbourVerdict.strong ? 0 : 1;
        final bStrong = b.verdict == NeighbourVerdict.strong ? 0 : 1;
        if (aStrong != bStrong) return aStrong - bStrong;
        final bySnr = b.snr.compareTo(a.snr);
        return bySnr != 0 ? bySnr : a.lastHeardSecs.compareTo(b.lastHeardSecs);
      });
    final applied = _applied;
    return [
      SectionHeader(l10n.timingTune_resultTitle),
      MeshCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.timingTune_strong('${count.strong}'),
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              l10n.timingTune_heardInAll('${count.neighbours.length}'),
              style: muted,
            ),
            Text(l10n.timingTune_strongRule, style: muted),
            const SizedBox(height: 8),
            if (count.uptimeSecs != null)
              Text(
                l10n.timingTune_uptime(
                  _ago(l10n, count.uptimeSecs!.toDouble()),
                ),
              ),
            Text(_clockText(l10n)),
            Text(
              count.discovered
                  ? l10n.timingTune_rounds('${count.rounds}')
                  : l10n.timingTune_noDiscovery,
            ),
            if (_tuner.lostLastRound) Text(l10n.timingTune_lostLastRound),
            const SizedBox(height: 12),
            Text(l10n.timingTune_valuesTitle, style: muted),
            const SizedBox(height: 4),
            Text(
              l10n.timingTune_current(
                _values(
                  l10n,
                  count.currentTx,
                  count.currentDirectTx,
                  count.currentRx,
                ),
              ),
              style: MeshTheme.mono(fontSize: 14),
            ),
            Text(
              l10n.timingTune_proposed(
                '${p.txDelay} / ${p.directTxDelay} / ${p.rxDelay}',
              ),
              style: MeshTheme.mono(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            if (count.alreadyRight) ...[
              const SizedBox(height: 8),
              Text(l10n.timingTune_alreadyRight),
            ],
            if (_phase == _Phase.counted && !count.alreadyRight) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: connector.isConnected ? _apply : null,
                icon: const Icon(Icons.send),
                label: Text(l10n.timingTune_send),
              ),
            ],
            if (applied != null) ...[
              const SizedBox(height: 8),
              Text(
                applied.verified
                    ? l10n.timingTune_applied
                    : l10n.timingTune_appliedMismatch(
                        _values(l10n, applied.tx, applied.directTx, applied.rx),
                      ),
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: applied.verified ? MeshPalette.signal : scheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
      if (neighbours.isNotEmpty) ...[
        SectionHeader(l10n.timingTune_neighboursTitle),
        MeshCard(
          child: Column(
            children: [
              for (final n in neighbours)
                _neighbourRow(connector, l10n, textTheme, scheme, n),
            ],
          ),
        ),
      ],
    ];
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            n.verdict == NeighbourVerdict.strong
                ? Icons.check_circle
                : Icons.remove_circle_outline,
            size: 18,
            color: n.verdict == NeighbourVerdict.strong
                ? MeshPalette.signal
                : scheme.onSurfaceVariant,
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

  Widget _actions(AppLocalizations l10n, bool connected) {
    if (_busy) {
      return Wrap(
        spacing: 12,
        runSpacing: 8,
        children: [
          OutlinedButton.icon(
            onPressed: _tuner.stop,
            icon: const Icon(Icons.stop),
            label: Text(l10n.timingTune_stop),
          ),
          if (_tuner.step == TuneStep.discover || _tuner.step == TuneStep.quiet)
            OutlinedButton(
              onPressed: _tuner.skipDiscovery,
              child: Text(l10n.timingTune_skip),
            ),
        ],
      );
    }
    final count = _count;
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        if (count == null)
          FilledButton.icon(
            onPressed: connected ? _start : null,
            icon: const Icon(Icons.radar),
            label: Text(l10n.timingTune_start),
          )
        else
          OutlinedButton.icon(
            onPressed: connected ? _start : null,
            icon: const Icon(Icons.radar),
            label: Text(l10n.timingTune_again),
          ),
      ],
    );
  }
}
