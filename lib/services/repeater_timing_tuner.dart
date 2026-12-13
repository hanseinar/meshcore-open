import 'package:flutter/foundation.dart';

/// Automatic tuning of a repeater's forwarding delays (`txdelay`,
/// `direct.txdelay`, `rxdelay`) from the neighbours it hears, the same way
/// MeshNO does it (meshno.github.io v2.6.4, commit 8585e52): sync the clock,
/// let the repeater discover its neighbours when its table may be thin,
/// count the strong ones and take the delays for that many.

class TimingValues {
  final String txDelay;
  final String directTxDelay;
  final String rxDelay;

  const TimingValues(this.txDelay, this.directTxDelay, this.rxDelay);

  List<String> get setCommands => [
    'set txdelay $txDelay',
    'set direct.txdelay $directTxDelay',
    'set rxdelay $rxDelay',
  ];

  @override
  bool operator ==(Object other) =>
      other is TimingValues &&
      other.txDelay == txDelay &&
      other.directTxDelay == directTxDelay &&
      other.rxDelay == rxDelay;

  @override
  int get hashCode => Object.hash(txDelay, directTxDelay, rxDelay);

  @override
  String toString() => '$txDelay / $directTxDelay / $rxDelay';
}

/// MeshNO's table: the row with the highest `from` not above the count.
const List<(int, TimingValues)> timingTable = [
  (0, TimingValues('1.2', '0.6', '3')),
  (4, TimingValues('1.3', '0.7', '3')),
  (5, TimingValues('1.4', '0.7', '3')),
  (6, TimingValues('1.5', '0.7', '4')),
  (7, TimingValues('1.6', '0.8', '4')),
  (8, TimingValues('1.7', '0.8', '4')),
  (9, TimingValues('1.8', '0.8', '5')),
  (10, TimingValues('1.9', '0.9', '6')),
  (11, TimingValues('2.0', '0.9', '7')),
  (12, TimingValues('2.0', '0.9', '8')),
];

TimingValues timingForStrongNeighbours(int count) {
  var values = timingTable.first.$2;
  for (final (from, row) in timingTable) {
    if (count >= from) values = row;
  }
  return values;
}

/// A neighbour counts when heard within four days with a positive SNR.
const int strongNeighbourMaxAgeSecs = 345600;

enum NeighbourVerdict { strong, old, weak, oldAndWeak }

NeighbourVerdict judgeNeighbour({
  required double snr,
  required int lastHeardSecs,
}) {
  final old = lastHeardSecs > strongNeighbourMaxAgeSecs;
  final weak = !(snr > 0);
  if (old && weak) return NeighbourVerdict.oldAndWeak;
  if (old) return NeighbourVerdict.old;
  if (weak) return NeighbourVerdict.weak;
  return NeighbourVerdict.strong;
}

class TuneNeighbour {
  final Uint8List prefix;
  final int lastHeardSecs;
  final double snr;

  const TuneNeighbour({
    required this.prefix,
    required this.lastHeardSecs,
    required this.snr,
  });

  String get prefixHex =>
      prefix.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  NeighbourVerdict get verdict =>
      judgeNeighbour(snr: snr, lastHeardSecs: lastHeardSecs);
}

int countStrongNeighbours(Iterable<TuneNeighbour> neighbours) =>
    neighbours.where((n) => n.verdict == NeighbourVerdict.strong).length;

/// One page of a GET_NEIGHBOURS binary reply:
/// `[total u16][count u16]` then per entry `[prefix][heard_secs_ago u32]
/// [snr*4 i8]` (simple_repeater/MyMesh.cpp).
class NeighbourPage {
  final int total;
  final List<TuneNeighbour> entries;

  const NeighbourPage(this.total, this.entries);

  static NeighbourPage? tryParse(Uint8List data, int prefixLength) {
    if (data.length < 4) return null;
    final view = ByteData.sublistView(data);
    final total = view.getUint16(0, Endian.little);
    final count = view.getUint16(2, Endian.little);
    final entrySize = prefixLength + 5;
    if (data.length < 4 + count * entrySize) return null;
    final entries = <TuneNeighbour>[];
    for (var i = 0; i < count; i++) {
      final at = 4 + i * entrySize;
      entries.add(
        TuneNeighbour(
          prefix: Uint8List.fromList(data.sublist(at, at + prefixLength)),
          lastHeardSecs: view.getUint32(at + prefixLength, Endian.little),
          snr: view.getInt8(at + prefixLength + 4) / 4.0,
        ),
      );
    }
    return NeighbourPage(total, entries);
  }
}

/// Neighbour discovery before counting. Under 24 h of uptime it always
/// runs (the table cannot be trusted yet); up to 85 h (the longest flood
/// advert interval) it runs unless the user turns it off; after that only
/// when the user turns it on.
enum DiscoveryChoice { auto, on, off }

const int discoveryForcedBelowSecs = 86400;
const int discoveryDefaultUpToSecs = 85 * 3600;
const int discoveryMinRounds = 2;
const int discoveryMaxRounds = 4;
const Duration discoveryQuiet = Duration(seconds: 20);

bool discoveryForced(int? uptimeSecs) =>
    uptimeSecs == null || uptimeSecs < discoveryForcedBelowSecs;

bool shouldDiscover(int? uptimeSecs, DiscoveryChoice choice) {
  if (discoveryForced(uptimeSecs)) return true;
  switch (choice) {
    case DiscoveryChoice.on:
      return true;
    case DiscoveryChoice.off:
      return false;
    case DiscoveryChoice.auto:
      return uptimeSecs! <= discoveryDefaultUpToSecs;
  }
}

/// After [roundsDone] rounds: at least two, at most four, and past two only
/// while the last round found someone new.
bool continueDiscovery(int roundsDone, {required bool foundNew}) {
  if (roundsDone < discoveryMinRounds) return true;
  if (roundsDone >= discoveryMaxRounds) return false;
  return foundNew;
}

bool isErrorReply(String reply) =>
    RegExp(r'^\s*(err|error|unknown)', caseSensitive: false).hasMatch(reply);

/// First number in a CLI reply such as `> 1.2`.
double? parseCliNumber(String reply) {
  final match = RegExp(r'-?\d+(?:\.\d+)?').firstMatch(reply);
  return match == null ? null : double.tryParse(match.group(0)!);
}

bool sameDelay(double? current, String wanted) {
  final value = double.tryParse(wanted);
  if (current == null || value == null) return false;
  return (current - value).abs() < 0.001;
}

/// Every request is tried up to four times, waiting 0.5, 1 and 2 s between
/// tries. The last two tries go by flood, in case the route is broken.
const int requestAttempts = 4;
const List<Duration> requestBackoff = [
  Duration(milliseconds: 500),
  Duration(seconds: 1),
  Duration(seconds: 2),
];
const int floodFromAttempt = 3;

/// Never wait less than this for a reply, however short the route.
const int minRequestTimeoutMs = 8000;

/// How many requests the count makes, for the estimate shown before start:
/// clock, status, the table (once per discovery round), and reading the
/// three current delays.
int countRequests({required int discoveryRounds, int tablePages = 1}) {
  final reads = discoveryRounds == 0 ? 1 : discoveryRounds;
  return 2 + reads * tablePages + discoveryRounds + 3;
}

/// Three `set` and three `get` to check them.
const int applyRequests = 6;

/// Time estimate from a typical reply time. [lowRounds] and [highRounds]
/// span what discovery may take.
class TuneEstimate {
  final Duration low;
  final Duration high;

  const TuneEstimate(this.low, this.high);

  static TuneEstimate forCount({
    required Duration perRequest,
    required int lowRounds,
    required int highRounds,
  }) {
    Duration total(int rounds) =>
        perRequest * countRequests(discoveryRounds: rounds) +
        discoveryQuiet * rounds;
    return TuneEstimate(total(lowRounds), total(highRounds));
  }
}

class TuneTimeoutException implements Exception {
  final String request;
  const TuneTimeoutException(this.request);

  @override
  String toString() => 'No reply to $request';
}

/// The repeater answered with an error.
class TuneRejectedException implements Exception {
  final String request;
  final String reply;
  const TuneRejectedException(this.request, this.reply);

  @override
  String toString() => '$request: $reply';
}

class TuneStoppedException implements Exception {
  const TuneStoppedException();
}

/// What the tuner needs from the radio. Each call sends one request and
/// waits for its reply, or throws when none comes in time.
abstract class RepeaterTuneLink {
  /// Hops on the route now; -1 when the repeater is reached by flood.
  int get hops;

  /// How long one request waits for a reply.
  int timeoutMs({required bool flood});

  Future<String> cli(String command, {required bool flood});

  Future<int> uptimeSecs({required bool flood});

  Future<NeighbourPage> neighbours(int offset, {required bool flood});
}

enum TuneStep { idle, clock, status, discover, quiet, table, current, done }

enum TuneClock { unknown, set, ahead, noAnswer, error }

class TuneCount {
  final List<TuneNeighbour> neighbours;
  final int strong;
  final int rounds;
  final bool discovered;
  final bool skipped;
  final int? uptimeSecs;
  final TimingValues proposed;
  final double? currentTx;
  final double? currentDirectTx;
  final double? currentRx;

  const TuneCount({
    required this.neighbours,
    required this.strong,
    required this.rounds,
    required this.discovered,
    required this.skipped,
    required this.uptimeSecs,
    required this.proposed,
    required this.currentTx,
    required this.currentDirectTx,
    required this.currentRx,
  });

  bool get alreadyRight =>
      sameDelay(currentTx, proposed.txDelay) &&
      sameDelay(currentDirectTx, proposed.directTxDelay) &&
      sameDelay(currentRx, proposed.rxDelay);
}

class TuneApplyResult {
  final bool verified;
  final double? tx;
  final double? directTx;
  final double? rx;

  const TuneApplyResult({
    required this.verified,
    required this.tx,
    required this.directTx,
    required this.rx,
  });
}

typedef TuneSleep = Future<void> Function(Duration duration);

/// Runs the tuning over a [RepeaterTuneLink] and reports progress for the
/// screen: the current step, round, try, quiet time left and the measured
/// reply times.
class RepeaterTimingTuner extends ChangeNotifier {
  RepeaterTimingTuner(
    this._link, {
    TuneSleep? sleep,
    DateTime Function()? now,
    void Function(String message)? log,
  }) : _sleep = sleep ?? Future<void>.delayed,
       _now = now ?? DateTime.now,
       _logger = log;

  final RepeaterTuneLink _link;
  final void Function(String message)? _logger;

  void _log(String message) => _logger?.call(message);
  final TuneSleep _sleep;
  final DateTime Function() _now;

  TuneStep step = TuneStep.idle;
  TuneClock clock = TuneClock.unknown;
  int round = 0;
  int attempt = 0;
  bool flooding = false;
  int quietLeftSecs = 0;
  int heard = 0;
  int requestsDone = 0;
  int requestsPlanned = 0;
  final List<Duration> replyTimes = [];

  /// The table did not come back after the last round; the one before is
  /// used.
  bool lostLastRound = false;

  bool _stop = false;
  bool _skip = false;
  bool _running = false;

  bool get running => _running;

  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _stop = true;
    super.dispose();
  }

  /// Middle reply time so far, the basis for the time left.
  Duration? get typicalReply {
    if (replyTimes.isEmpty) return null;
    final sorted = [...replyTimes]..sort();
    return sorted[sorted.length ~/ 2];
  }

  /// Discovery rounds still to come after the one in progress, counting
  /// only the minimum of two.
  int quietRoundsLeft = 0;

  /// Time left from the typical reply time: requests still planned plus
  /// the quiet time still to come.
  Duration? remaining() {
    final typical = typicalReply;
    if (typical == null) return null;
    final left = (requestsPlanned - requestsDone).clamp(0, 1000);
    final quietNow = step == TuneStep.discover
        ? discoveryQuiet
        : Duration(seconds: quietLeftSecs);
    return typical * left + discoveryQuiet * quietRoundsLeft + quietNow;
  }

  void stop() {
    _stop = true;
    notifyListeners();
  }

  /// Ends discovery after the round in progress.
  void skipDiscovery() {
    _skip = true;
    notifyListeners();
  }

  void _check() {
    if (_stop) throw const TuneStoppedException();
  }

  Future<T> _request<T>(
    String name,
    Future<T> Function(bool flood) send,
  ) async {
    for (var tryNo = 1; tryNo <= requestAttempts; tryNo++) {
      _check();
      if (tryNo > 1) {
        await _sleep(requestBackoff[tryNo - 2]);
        _check();
      }
      attempt = tryNo;
      flooding = tryNo >= floodFromAttempt;
      notifyListeners();
      final waitMs = _link.timeoutMs(flood: flooding);
      _log(
        '$name: try $tryNo of $requestAttempts'
        '${flooding ? ' by flood' : ' on ${_link.hops} hops'}, '
        'waits up to $waitMs ms',
      );
      final started = _now();
      try {
        final result = await send(flooding);
        final took = _now().difference(started);
        replyTimes.add(took);
        _log('$name: reply after ${took.inMilliseconds} ms');
        requestsDone++;
        attempt = 0;
        flooding = false;
        notifyListeners();
        return result;
      } on TuneStoppedException {
        rethrow;
      } on TuneRejectedException {
        rethrow;
      } catch (e) {
        _log('$name: no reply ($e)');
        if (tryNo == requestAttempts) {
          attempt = 0;
          flooding = false;
          notifyListeners();
          throw TuneTimeoutException(name);
        }
      }
    }
    throw TuneTimeoutException(name);
  }

  Future<void> _quiet() async {
    step = TuneStep.quiet;
    for (var left = discoveryQuiet.inSeconds; left > 0; left--) {
      _check();
      if (_skip) break;
      quietLeftSecs = left;
      notifyListeners();
      await _sleep(const Duration(seconds: 1));
    }
    quietLeftSecs = 0;
    notifyListeners();
  }

  Future<List<TuneNeighbour>> _readTable() async {
    step = TuneStep.table;
    notifyListeners();
    final all = <String, TuneNeighbour>{};
    var offset = 0;
    var firstPage = true;
    while (true) {
      final page = await _request(
        'neighbours',
        (flood) => _link.neighbours(offset, flood: flood),
      );
      for (final entry in page.entries) {
        all[entry.prefixHex] = entry;
      }
      if (firstPage) {
        final pages = page.entries.isEmpty
            ? 1
            : (page.total / page.entries.length).ceil();
        requestsPlanned += pages - 1;
        firstPage = false;
      }
      offset += page.entries.length;
      if (page.entries.isEmpty || offset >= page.total) break;
    }
    return all.values.toList();
  }

  Future<TuneCount> count(DiscoveryChoice choice) async {
    if (_running) throw StateError('Tuning already running');
    _running = true;
    _stop = false;
    _skip = false;
    round = 0;
    heard = 0;
    requestsDone = 0;
    requestsPlanned = countRequests(discoveryRounds: 0);
    replyTimes.clear();
    clock = TuneClock.unknown;
    try {
      step = TuneStep.clock;
      notifyListeners();
      try {
        final reply = await _request(
          'clock sync',
          (flood) => _link.cli('clock sync', flood: flood),
        );
        if (RegExp(
          'cannot go backwards',
          caseSensitive: false,
        ).hasMatch(reply)) {
          clock = TuneClock.ahead;
        } else if (isErrorReply(reply)) {
          clock = TuneClock.error;
        } else {
          clock = TuneClock.set;
        }
      } on TuneTimeoutException {
        clock = TuneClock.noAnswer;
      }
      _log('Clock: ${clock.name}');
      notifyListeners();

      step = TuneStep.status;
      notifyListeners();
      int? uptime;
      try {
        uptime = await _request(
          'status',
          (flood) => _link.uptimeSecs(flood: flood),
        );
      } on TuneTimeoutException {
        uptime = null;
      }

      final discover = shouldDiscover(uptime, choice);
      _log(
        'Uptime: ${uptime ?? 'unknown'} s, discovery: '
        '${discover ? 'yes' : 'no'} (${choice.name})',
      );
      var table = <TuneNeighbour>[];
      if (discover) {
        requestsPlanned = countRequests(discoveryRounds: discoveryMinRounds);
        final seen = <String>{};
        lostLastRound = false;
        while (true) {
          round++;
          quietRoundsLeft = (discoveryMinRounds - round).clamp(0, 4);
          step = TuneStep.discover;
          notifyListeners();
          final asked = await _request(
            'discover.neighbors',
            (flood) => _link.cli('discover.neighbors', flood: flood),
          );
          if (isErrorReply(asked)) {
            throw TuneRejectedException('discover.neighbors', asked.trim());
          }
          await _quiet();
          try {
            table = await _readTable();
          } on TuneTimeoutException {
            // A later round that does not come back keeps the last table.
            if (round == 1) rethrow;
            lostLastRound = true;
            break;
          }
          heard = table.length;
          _log('Round $round: ${table.length} neighbours in the table');
          final before = seen.length;
          seen.addAll(table.map((n) => n.prefixHex));
          final fresh = seen.length > before;
          notifyListeners();
          if (_skip || !continueDiscovery(round, foundNew: fresh)) break;
          if (round >= discoveryMinRounds) requestsPlanned += 2;
        }
      } else {
        table = await _readTable();
        heard = table.length;
      }

      step = TuneStep.current;
      notifyListeners();
      final current = <double?>[];
      for (final key in ['txdelay', 'direct.txdelay', 'rxdelay']) {
        try {
          final reply = await _request(
            'get $key',
            (flood) => _link.cli('get $key', flood: flood),
          );
          current.add(parseCliNumber(reply));
        } on TuneTimeoutException {
          current.add(null);
        }
      }

      final strong = countStrongNeighbours(table);
      for (final n in table) {
        _log(
          'Neighbour ${n.prefixHex}: SNR ${n.snr} dB, '
          'heard ${n.lastHeardSecs} s ago, ${n.verdict.name}',
        );
      }
      final proposed = timingForStrongNeighbours(strong);
      _log(
        'Strong: $strong of ${table.length}. Now ${current[0]} / '
        '${current[1]} / ${current[2]}, MeshNO $proposed',
      );
      step = TuneStep.done;
      notifyListeners();
      return TuneCount(
        neighbours: table,
        strong: strong,
        rounds: round,
        discovered: discover,
        skipped: _skip,
        uptimeSecs: uptime,
        proposed: proposed,
        currentTx: current[0],
        currentDirectTx: current[1],
        currentRx: current[2],
      );
    } finally {
      _running = false;
      attempt = 0;
      flooding = false;
      quietLeftSecs = 0;
      quietRoundsLeft = 0;
      if (step != TuneStep.done) step = TuneStep.idle;
      notifyListeners();
    }
  }

  /// Sends the three `set` lines, then reads them back.
  Future<TuneApplyResult> apply(TimingValues values) async {
    if (_running) throw StateError('Tuning already running');
    _running = true;
    _stop = false;
    requestsDone = 0;
    requestsPlanned = applyRequests;
    try {
      for (final command in values.setCommands) {
        final reply = await _request(
          command,
          (flood) => _link.cli(command, flood: flood),
        );
        if (isErrorReply(reply)) {
          throw TuneRejectedException(command, reply.trim());
        }
      }
      final read = <double?>[];
      for (final key in ['txdelay', 'direct.txdelay', 'rxdelay']) {
        try {
          final reply = await _request(
            'get $key',
            (flood) => _link.cli('get $key', flood: flood),
          );
          read.add(parseCliNumber(reply));
        } on TuneTimeoutException {
          read.add(null);
        }
      }
      _log('Read back ${read[0]} / ${read[1]} / ${read[2]}');
      return TuneApplyResult(
        verified:
            sameDelay(read[0], values.txDelay) &&
            sameDelay(read[1], values.directTxDelay) &&
            sameDelay(read[2], values.rxDelay),
        tx: read[0],
        directTx: read[1],
        rx: read[2],
      );
    } finally {
      _running = false;
      attempt = 0;
      flooding = false;
      notifyListeners();
    }
  }
}
