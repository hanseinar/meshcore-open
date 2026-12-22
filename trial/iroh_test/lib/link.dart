import 'dart:async';
import 'dart:typed_data';

import 'package:iroh_quic/iroh_quic.dart';

/// Plain Dart, shared by the app and tool/peer.dart.
///
/// The client sends a small numbered packet every [pingInterval] and the host
/// returns it unchanged. Nothing else is accepted, so the code in the QR gives
/// access to an echo and to nothing on the PC.
const fjerntestAlpn = 'la8dka/fjerntest/0';
const packetSize = 100;
const pingInterval = Duration(seconds: 2);
const replyTimeout = Duration(seconds: 5);
const connectTimeout = Duration(seconds: 10);
const _codePrefix = 'mcfjerntest:';

String encodeCode(EndpointAddr addr) {
  final relay = addr.relayUrls.isEmpty ? '' : '|${addr.relayUrls.first.value}';
  return '$_codePrefix${addr.id.toZ32()}$relay';
}

/// Throws [FormatException] when [text] is not a code from this app.
EndpointAddr decodeCode(String text) {
  final t = text.trim();
  if (!t.startsWith(_codePrefix)) {
    throw const FormatException('Dette er ikke en kode fra Fjerntest');
  }
  final parts = t.substring(_codePrefix.length).split('|');
  try {
    return EndpointAddr(
      PublicKey.fromZ32(parts[0]),
      relayUrls: [if (parts.length > 1) RelayUrl.parse(parts[1])],
    );
  } on IrohException {
    throw const FormatException('Koden er skadet eller ikke komplett');
  }
}

enum NetRoute { none, relay, direct }

NetRoute routeOf(List<PathInfo> paths) {
  for (final p in paths) {
    if (p.isSelected) return p.isRelay ? NetRoute.relay : NetRoute.direct;
  }
  return NetRoute.none;
}

typedef Log = void Function(String line);

class Host {
  Host({required this.log, required this.onChange});

  final Log log;
  final void Function() onChange;
  Endpoint? _endpoint;
  final List<StreamSubscription<Object?>> _subs = [];
  final Set<Connection> connections = {};
  bool relayOnline = false;
  String? relayError;
  String? code;
  int echoed = 0;

  /// Packets that did not open a connection. Also counts late answers from
  /// relays to iroh's own address checks, so it grows without any phone.
  int rejected = 0;

  Future<void> start(SecretKey key) async {
    final ep = await Endpoint.bind(
      secretKey: key,
      alpns: [fjerntestAlpn.codeUnits],
    );
    _endpoint = ep;
    code = encodeCode(ep.addr);
    _subs.add(
      ep.watchAddr().listen((addr) {
        code = encodeCode(addr);
        onChange();
      }),
    );
    _subs.add(
      ep.homeRelayStatus().listen((list) {
        final online = list.any((r) => r.connected);
        relayError = online || list.isEmpty ? null : list.first.lastError;
        if (online != relayOnline) {
          relayOnline = online;
          log(online ? 'Klar, kontakt med relé' : 'Mistet kontakt med relé');
        }
        onChange();
      }),
    );
    unawaited(_acceptLoop(ep));
  }

  Future<void> _acceptLoop(Endpoint ep) async {
    while (!ep.isClosed) {
      try {
        final conn = await ep.accept();
        if (conn == null) return;
        unawaited(_serve(conn));
      } on IrohException {
        rejected++;
        onChange();
      }
    }
  }

  Future<void> _serve(Connection conn) async {
    final who = conn.remoteId.fmtShort();
    // The phone came back before its old connection had timed out here.
    for (final old in [...connections]) {
      if (old.remoteId == conn.remoteId) old.close();
    }
    connections.add(conn);
    log('Mobil $who koblet til');
    onChange();
    var route = NetRoute.none;
    final sub = conn.pathsStream().listen((paths) {
      final now = routeOf(paths);
      if (now != route && now != NetRoute.none) {
        route = now;
        log('Mobil $who: ${routeText(now)}');
        onChange();
      }
    }, onError: (_) {});
    try {
      final (send, recv) = await conn.acceptBi();
      while (true) {
        await send.writeAll(await recv.readExact(packetSize));
        echoed++;
        onChange();
      }
    } on IrohException {
      // The phone left or lost its connection; it reconnects by itself.
    } finally {
      await sub.cancel();
      conn.close();
      connections.remove(conn);
      log('Mobil $who koblet fra');
      onChange();
    }
  }

  Future<void> stop() async {
    for (final s in _subs) {
      await s.cancel();
    }
    await _endpoint?.close();
  }
}

String routeText(NetRoute r) => switch (r) {
  NetRoute.direct => 'direkte forbindelse',
  NetRoute.relay => 'via relé',
  NetRoute.none => 'ingen forbindelse',
};

class _Abort implements Exception {}

class Client {
  Client({required this.log, required this.onChange});

  final Log log;
  final void Function() onChange;

  NetRoute route = NetRoute.none;
  bool running = false;
  int sent = 0;
  int received = 0;
  int connects = 0;
  int relayReplies = 0;
  int directReplies = 0;
  Duration? connectTime;
  Duration longestGap = Duration.zero;
  final List<int> rttMs = [];
  DateTime? _lastReply;
  Completer<void> _abort = Completer<void>();

  /// Connects to [target] and reconnects until [stop].
  Future<void> run(EndpointAddr target) async {
    running = true;
    log('Starter');
    // One key for the whole run, so the PC sees the same phone come back.
    final key = SecretKey.generate();
    while (running) {
      Endpoint? ep;
      _abort = Completer<void>();
      try {
        // A new endpoint each time: after a freeze or a network change the
        // old one may hold dead sockets and a dead relay connection.
        ep = await Endpoint.bind(secretKey: key);
        await _session(ep, target);
      } on IrohException catch (e) {
        if (running) log('Brudd: ${e.message}');
      } on TimeoutException catch (e) {
        if (running) log(e.message ?? 'Ingen svar');
      } on FormatException catch (e) {
        log(e.message);
      } on _Abort {
        // stop() or reconnectNow()
      }
      final aborted = _abort.isCompleted;
      unawaited(ep?.close().catchError((_) {}));
      route = NetRoute.none;
      onChange();
      if (running && !aborted) {
        await Future<void>.delayed(const Duration(seconds: 1));
      }
    }
    log('Stoppet');
    onChange();
  }

  /// [f], but gives up after [limit] or as soon as [_abort] completes.
  Future<T> _guard<T>(Future<T> f, Duration limit, String message) {
    final abort = _abort.future.then<T>((_) => throw _Abort());
    // Whichever loses the race may still fail later.
    abort.ignore();
    f.ignore();
    return Future.any([f, abort]).timeout(
      limit,
      onTimeout: () => throw TimeoutException(message),
    );
  }

  Future<void> _session(Endpoint ep, EndpointAddr target) async {
    final clock = Stopwatch()..start();
    StreamSubscription<List<PathInfo>>? sub;
    Connection? conn;
    try {
      final link = await _guard(
        ep.connect(target, fjerntestAlpn.codeUnits),
        connectTimeout,
        'Fikk ikke kontakt med PC-en, prøver igjen',
      );
      conn = link;
      connects++;
      connectTime = clock.elapsed;
      log('Tilkoblet på ${clock.elapsedMilliseconds} ms');
      sub = link.pathsStream().listen((paths) {
        final now = routeOf(paths);
        if (now != route && now != NetRoute.none) {
          route = now;
          log(
            'Rute: ${routeText(now)} '
            '(${clock.elapsedMilliseconds} ms etter start)',
          );
          onChange();
        }
      }, onError: (_) {});
      final (send, recv) = await _guard(
        link.openBi(),
        replyTimeout,
        'Ingen svar',
      );
      var first = true;
      while (running) {
        final number = sent++;
        final packet = Uint8List(packetSize);
        ByteData.sublistView(packet).setUint32(0, number);
        final t = Stopwatch()..start();
        final lost = 'Mistet kontakten, ingen svar på ${replyTimeout.inSeconds} s';
        await _guard(send.writeAll(packet), replyTimeout, lost);
        final reply = await _guard(
          recv.readExact(packetSize),
          replyTimeout,
          lost,
        );
        if (ByteData.sublistView(reply).getUint32(0) != number) {
          throw const FormatException('Feil svar fra PC-en');
        }
        received++;
        rttMs.add(t.elapsedMilliseconds);
        _noteReply(first);
        first = false;
        if (route == NetRoute.direct) directReplies++;
        if (route == NetRoute.relay) relayReplies++;
        onChange();
        await _guard(
          Future<void>.delayed(pingInterval),
          pingInterval * 2,
          'Ingen svar',
        );
      }
    } finally {
      await sub?.cancel();
      conn?.close();
    }
  }

  // Wall clock on purpose: a stopwatch may stand still while Android sleeps.
  void _noteReply(bool afterReconnect) {
    final now = DateTime.now();
    final last = _lastReply;
    if (last != null) {
      final gap = now.difference(last);
      if (gap > longestGap) longestGap = gap;
      if (afterReconnect || gap > pingInterval * 3) {
        log('Svar igjen etter ${_seconds(gap)} uten kontakt');
      }
    }
    _lastReply = now;
  }

  static String _seconds(Duration d) =>
      '${(d.inMilliseconds / 1000).toStringAsFixed(1).replaceAll('.', ',')} s';

  /// Call when the app is opened again: replaces a connection that has been
  /// silent instead of waiting for it to time out.
  void resumed() {
    final last = _lastReply;
    if (!running || last == null) return;
    if (DateTime.now().difference(last) > pingInterval * 2) reconnectNow();
  }

  void reconnectNow() {
    if (!_abort.isCompleted) _abort.complete();
  }

  void stop() {
    running = false;
    reconnectNow();
  }

  String summary() {
    final sorted = [...rttMs]..sort();
    final median = sorted.isEmpty ? '-' : '${sorted[sorted.length ~/ 2]} ms';
    final worst = sorted.isEmpty ? '-' : '${sorted.last} ms';
    return 'Sendt $sent, svar $received\n'
        'Direkte $directReplies, via relé $relayReplies\n'
        'Svartid median $median, høyest $worst\n'
        'Oppkoblinger $connects, siste tok '
        '${connectTime == null ? '-' : '${connectTime!.inMilliseconds} ms'}\n'
        'Lengste opphold mellom svar ${_seconds(longestGap)}';
  }
}
