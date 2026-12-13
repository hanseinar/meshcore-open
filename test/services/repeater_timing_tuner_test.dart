import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/services/repeater_timing_tuner.dart';

TuneNeighbour _n(int id, {double snr = 5, int heard = 3600}) => TuneNeighbour(
  prefix: Uint8List.fromList([id, 0, 0, 0]),
  lastHeardSecs: heard,
  snr: snr,
);

class _FakeLink implements RepeaterTuneLink {
  _FakeLink({
    required this.uptime,
    List<List<TuneNeighbour>>? tables,
    this.pageSize = 14,
  }) : tables = tables ?? [[]];

  final int? uptime;
  final List<List<TuneNeighbour>> tables;
  final int pageSize;
  final List<String> sent = [];
  final List<bool> floods = [];
  final Map<String, int> failFirst = {};
  final Map<String, String> replies = {
    'clock sync': 'OK',
    'discover.neighbors': 'OK',
    'get txdelay': '> 0.5',
    'get direct.txdelay': '> 0.3',
    'get rxdelay': '> 0.0',
  };
  int _discoveries = 0;

  bool _fail(String name) {
    final left = failFirst[name] ?? 0;
    if (left > 0) {
      failFirst[name] = left - 1;
      return true;
    }
    return false;
  }

  @override
  int get hops => 4;

  @override
  int timeoutMs({required bool flood}) => 8000;

  @override
  Future<String> cli(String command, {required bool flood}) async {
    sent.add(command);
    floods.add(flood);
    if (_fail(command)) throw Exception('timeout');
    if (command == 'discover.neighbors') _discoveries++;
    if (command.startsWith('set ')) {
      final parts = command.split(' ');
      replies['get ${parts[1]}'] = '> ${parts[2]}';
      return 'OK';
    }
    return replies[command] ?? 'ERR: unknown';
  }

  @override
  Future<NeighbourPage> neighbours(int offset, {required bool flood}) async {
    sent.add('neighbours $offset');
    floods.add(flood);
    if (_fail('neighbours')) throw Exception('timeout');
    final index = _discoveries == 0
        ? 0
        : (_discoveries - 1).clamp(0, tables.length - 1);
    final table = tables[index];
    final end = (offset + pageSize).clamp(0, table.length);
    return NeighbourPage(table.length, table.sublist(offset, end));
  }

  @override
  Future<int> uptimeSecs({required bool flood}) async {
    sent.add('status');
    floods.add(flood);
    if (uptime == null) throw Exception('timeout');
    return uptime!;
  }
}

Future<void> _noSleep(Duration _) async {}

void main() {
  group('timing table', () {
    test('matches MeshNO v2.6.4', () {
      expect(
        timingForStrongNeighbours(0),
        const TimingValues('1.2', '0.6', '3'),
      );
      expect(
        timingForStrongNeighbours(3),
        const TimingValues('1.2', '0.6', '3'),
      );
      expect(
        timingForStrongNeighbours(4),
        const TimingValues('1.3', '0.7', '3'),
      );
      expect(
        timingForStrongNeighbours(6),
        const TimingValues('1.5', '0.7', '4'),
      );
      expect(
        timingForStrongNeighbours(9),
        const TimingValues('1.8', '0.8', '5'),
      );
      expect(
        timingForStrongNeighbours(11),
        const TimingValues('2.0', '0.9', '7'),
      );
      expect(
        timingForStrongNeighbours(12),
        const TimingValues('2.0', '0.9', '8'),
      );
      expect(
        timingForStrongNeighbours(40),
        const TimingValues('2.0', '0.9', '8'),
      );
    });

    test('set commands', () {
      expect(const TimingValues('1.3', '0.7', '3').setCommands, [
        'set txdelay 1.3',
        'set direct.txdelay 0.7',
        'set rxdelay 3',
      ]);
    });
  });

  group('strong neighbour', () {
    test('needs positive SNR and four days at most', () {
      expect(
        judgeNeighbour(snr: 0.25, lastHeardSecs: strongNeighbourMaxAgeSecs),
        NeighbourVerdict.strong,
      );
      expect(judgeNeighbour(snr: 0, lastHeardSecs: 10), NeighbourVerdict.weak);
      expect(
        judgeNeighbour(snr: 3, lastHeardSecs: strongNeighbourMaxAgeSecs + 1),
        NeighbourVerdict.old,
      );
      expect(
        judgeNeighbour(snr: -2, lastHeardSecs: 400000),
        NeighbourVerdict.oldAndWeak,
      );
    });
  });

  group('discovery', () {
    test('forced under 24 h or unknown uptime', () {
      expect(shouldDiscover(null, DiscoveryChoice.off), isTrue);
      expect(shouldDiscover(86399, DiscoveryChoice.off), isTrue);
      expect(discoveryForced(86400), isFalse);
    });

    test('auto up to 85 h', () {
      expect(shouldDiscover(85 * 3600, DiscoveryChoice.auto), isTrue);
      expect(shouldDiscover(85 * 3600 + 1, DiscoveryChoice.auto), isFalse);
      expect(shouldDiscover(200 * 3600, DiscoveryChoice.on), isTrue);
      expect(shouldDiscover(30 * 3600, DiscoveryChoice.off), isFalse);
    });

    test('two to four rounds, past two only while new ones turn up', () {
      expect(continueDiscovery(1, foundNew: false), isTrue);
      expect(continueDiscovery(2, foundNew: false), isFalse);
      expect(continueDiscovery(2, foundNew: true), isTrue);
      expect(continueDiscovery(3, foundNew: true), isTrue);
      expect(continueDiscovery(4, foundNew: true), isFalse);
    });
  });

  group('parsing', () {
    test('neighbour page', () {
      final data = Uint8List.fromList([
        2, 0, 2, 0, //
        0xAA, 0xBB, 0xCC, 0xDD, 0x10, 0x0E, 0, 0, 20, //
        0x11, 0x22, 0x33, 0x44, 1, 0, 0, 0, 0xF8, //
      ]);
      final page = NeighbourPage.tryParse(data, 4)!;
      expect(page.total, 2);
      expect(page.entries, hasLength(2));
      expect(page.entries[0].prefixHex, 'aabbccdd');
      expect(page.entries[0].lastHeardSecs, 3600);
      expect(page.entries[0].snr, 5.0);
      expect(page.entries[1].snr, -2.0);
      expect(
        NeighbourPage.tryParse(Uint8List.fromList([2, 0, 2, 0]), 4),
        isNull,
      );
    });

    test('cli number', () {
      expect(parseCliNumber('> 1.2'), 1.2);
      expect(parseCliNumber('> 3'), 3.0);
      expect(parseCliNumber('ERR'), isNull);
      expect(sameDelay(2.0, '2.0'), isTrue);
      expect(sameDelay(0.6, '0.7'), isFalse);
    });

    test('request count', () {
      expect(countRequests(discoveryRounds: 0), 6);
      expect(countRequests(discoveryRounds: 2), 9);
      expect(countRequests(discoveryRounds: 4), 13);
    });
  });

  group('tuner', () {
    test('long uptime, no discovery: counts and proposes', () async {
      final link = _FakeLink(
        uptime: 10 * 86400,
        tables: [
          [_n(1), _n(2), _n(3), _n(4), _n(5, snr: -1), _n(6, heard: 500000)],
        ],
      );
      final tuner = RepeaterTimingTuner(link, sleep: _noSleep);
      final result = await tuner.count(DiscoveryChoice.auto);
      expect(result.discovered, isFalse);
      expect(result.strong, 4);
      expect(result.proposed, const TimingValues('1.3', '0.7', '3'));
      expect(result.alreadyRight, isFalse);
      expect(tuner.clock, TuneClock.set);
      expect(link.sent, [
        'clock sync',
        'status',
        'neighbours 0',
        'get txdelay',
        'get direct.txdelay',
        'get rxdelay',
      ]);
      expect(tuner.requestsDone, 6);
    });

    test('short uptime runs at least two rounds', () async {
      final link = _FakeLink(
        uptime: 3600,
        tables: [
          [_n(1)],
          [_n(1)],
        ],
      );
      final tuner = RepeaterTimingTuner(link, sleep: _noSleep);
      final result = await tuner.count(DiscoveryChoice.off);
      expect(result.discovered, isTrue);
      expect(result.rounds, 2);
      expect(link.sent.where((c) => c == 'discover.neighbors'), hasLength(2));
    });

    test('keeps going while new neighbours turn up, at most four', () async {
      final link = _FakeLink(
        uptime: 3600,
        tables: [
          [_n(1)],
          [_n(1), _n(2)],
          [_n(1), _n(2), _n(3)],
          [_n(1), _n(2), _n(3), _n(4)],
        ],
      );
      final tuner = RepeaterTimingTuner(link, sleep: _noSleep);
      final result = await tuner.count(DiscoveryChoice.auto);
      expect(result.rounds, 4);
      expect(result.strong, 4);
    });

    test('reads every page of a long table', () async {
      final table = List.generate(30, (i) => _n(i + 1));
      final link = _FakeLink(uptime: 10 * 86400, tables: [table]);
      final tuner = RepeaterTimingTuner(link, sleep: _noSleep);
      final result = await tuner.count(DiscoveryChoice.off);
      expect(result.neighbours, hasLength(30));
      expect(result.strong, 30);
      expect(link.sent.where((c) => c.startsWith('neighbours')), [
        'neighbours 0',
        'neighbours 14',
        'neighbours 28',
      ]);
    });

    test('retries, and floods from the third try', () async {
      final link = _FakeLink(uptime: 10 * 86400, tables: [[]])
        ..failFirst['clock sync'] = 2
        ..failFirst['neighbours'] = 3;
      final waits = <Duration>[];
      final tuner = RepeaterTimingTuner(link, sleep: (d) async => waits.add(d));
      final result = await tuner.count(DiscoveryChoice.off);
      expect(tuner.clock, TuneClock.set);
      expect(result.strong, 0);
      expect(link.floods.sublist(0, 3), [false, false, true]);
      final tableTries = [
        for (var i = 0; i < link.sent.length; i++)
          if (link.sent[i].startsWith('neighbours')) link.floods[i],
      ];
      expect(tableTries, [false, false, true, true]);
      expect(waits, [
        const Duration(milliseconds: 500),
        const Duration(seconds: 1),
        const Duration(milliseconds: 500),
        const Duration(seconds: 1),
        const Duration(seconds: 2),
      ]);
    });

    test('no reply to the table after four tries fails', () async {
      final link = _FakeLink(uptime: 10 * 86400)..failFirst['neighbours'] = 4;
      final tuner = RepeaterTimingTuner(link, sleep: _noSleep);
      await expectLater(
        tuner.count(DiscoveryChoice.off),
        throwsA(isA<TuneTimeoutException>()),
      );
      expect(tuner.running, isFalse);
    });

    test('clock ahead is not an error', () async {
      final link = _FakeLink(uptime: 10 * 86400)
        ..replies['clock sync'] = 'ERR: clock cannot go backwards';
      final tuner = RepeaterTimingTuner(link, sleep: _noSleep);
      await tuner.count(DiscoveryChoice.off);
      expect(tuner.clock, TuneClock.ahead);
    });

    test('values already right', () async {
      final link = _FakeLink(uptime: 10 * 86400)
        ..replies['get txdelay'] = '> 1.2'
        ..replies['get direct.txdelay'] = '> 0.6'
        ..replies['get rxdelay'] = '> 3';
      final tuner = RepeaterTimingTuner(link, sleep: _noSleep);
      final result = await tuner.count(DiscoveryChoice.off);
      expect(result.alreadyRight, isTrue);
    });

    test('stop ends the run', () async {
      final link = _FakeLink(uptime: 3600, tables: [[], []]);
      late RepeaterTimingTuner tuner;
      tuner = RepeaterTimingTuner(
        link,
        sleep: (d) async {
          if (tuner.step == TuneStep.quiet) tuner.stop();
        },
      );
      await expectLater(
        tuner.count(DiscoveryChoice.auto),
        throwsA(isA<TuneStoppedException>()),
      );
      expect(link.sent.where((c) => c.startsWith('neighbours')), isEmpty);
    });

    test('apply sets and reads back', () async {
      final link = _FakeLink(uptime: 10 * 86400);
      final tuner = RepeaterTimingTuner(link, sleep: _noSleep);
      final result = await tuner.apply(const TimingValues('1.4', '0.7', '3'));
      expect(result.verified, isTrue);
      expect(link.sent, [
        'set txdelay 1.4',
        'set direct.txdelay 0.7',
        'set rxdelay 3',
        'get txdelay',
        'get direct.txdelay',
        'get rxdelay',
      ]);
    });

    test('apply stops on an error reply', () async {
      final link = _RejectingLink();
      final tuner = RepeaterTimingTuner(link, sleep: _noSleep);
      await expectLater(
        tuner.apply(const TimingValues('1.4', '0.7', '3')),
        throwsA(isA<TuneRejectedException>()),
      );
      expect(link.sent, ['set txdelay 1.4']);
    });

    test('time left follows the typical reply time', () async {
      var clock = DateTime(2026);
      final link = _FakeLink(uptime: 10 * 86400);
      final tuner = RepeaterTimingTuner(
        link,
        sleep: _noSleep,
        now: () {
          clock = clock.add(const Duration(seconds: 3));
          return clock;
        },
      );
      await tuner.count(DiscoveryChoice.off);
      expect(tuner.typicalReply, const Duration(seconds: 3));
    });
  });

  test('estimate spans discovery rounds', () {
    final e = TuneEstimate.forCount(
      perRequest: const Duration(seconds: 5),
      lowRounds: 0,
      highRounds: 4,
    );
    expect(e.low, const Duration(seconds: 30));
    expect(e.high, const Duration(seconds: 13 * 5 + 80));
  });
}

class _RejectingLink extends _FakeLink {
  _RejectingLink() : super(uptime: 10 * 86400);

  @override
  Future<String> cli(String command, {required bool flood}) async {
    sent.add(command);
    floods.add(flood);
    return 'ERR: bad value';
  }
}
