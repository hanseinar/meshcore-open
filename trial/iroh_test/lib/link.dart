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
const replyTimeout = Duration(seconds: 10);
const connectTimeout = Duration(seconds: 30);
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
      } on IrohException catch (e) {
        log('Et tilkoblingsforsøk feilet: ${e.message}');
      }
    }
  }

  Future<void> _serve(Connection conn) async {
    final who = conn.remoteId.fmtShort();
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
  final List<int> rttMs = [];
  Completer<void> _wake = Completer<void>();
  Endpoint? _endpoint;
  Connection? _conn;

  /// Connects to [target] and reconnects until [stop].
  Future<void> run(EndpointAddr target) async {
    running = true;
    log('Starter');
    try {
      final ep = await Endpoint.bind();
      _endpoint = ep;
      while (running) {
        await _session(ep, target);
        route = NetRoute.none;
        onChange();
        if (running) await _pause(const Duration(seconds: 2));
      }
    } on IrohException catch (e) {
      log('Kunne ikke starte: ${e.message}');
    } finally {
      running = false;
      await _endpoint?.close();
      _endpoint = null;
      log('Stoppet');
      onChange();
    }
  }

  Future<void> _session(Endpoint ep, EndpointAddr target) async {
    final clock = Stopwatch()..start();
    StreamSubscription<List<PathInfo>>? sub;
    Connection? conn;
    try {
      final pending = ep.connect(target, fjerntestAlpn.codeUnits);
      conn = await pending.timeout(
        connectTimeout,
        onTimeout: () {
          // It may still succeed later; nobody would use it then.
          pending.then((c) => c.close(), onError: (_) {});
          throw TimeoutException('Ingen svar fra PC-en');
        },
      );
      if (!running) return;
      _conn = conn;
      connects++;
      connectTime = clock.elapsed;
      log('Tilkoblet på ${clock.elapsedMilliseconds} ms');
      sub = conn.pathsStream().listen((paths) {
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
      final (send, recv) = await conn.openBi();
      while (running) {
        final packet = Uint8List(packetSize);
        ByteData.sublistView(packet).setUint32(0, sent);
        sent++;
        final t = Stopwatch()..start();
        await send.writeAll(packet).timeout(replyTimeout);
        final reply = await recv.readExact(packetSize).timeout(replyTimeout);
        if (ByteData.sublistView(reply).getUint32(0) != sent - 1) {
          throw const FormatException('Feil svar fra PC-en');
        }
        received++;
        rttMs.add(t.elapsedMilliseconds);
        if (route == NetRoute.direct) directReplies++;
        if (route == NetRoute.relay) relayReplies++;
        onChange();
        await _pause(pingInterval);
      }
    } on TimeoutException catch (e) {
      if (running) log(e.message ?? 'Mistet kontakten, ingen svar på 10 s');
    } on IrohException catch (e) {
      if (running) log('Brudd: ${e.message}');
    } on FormatException catch (e) {
      log(e.message);
    } finally {
      await sub?.cancel();
      conn?.close();
      _conn = null;
    }
  }

  Future<void> _pause(Duration d) => Future.any([
    Future<void>.delayed(d),
    _wake.future,
  ]);

  void stop() {
    running = false;
    _conn?.close();
    if (!_wake.isCompleted) _wake.complete();
    _wake = Completer<void>();
  }

  String summary() {
    final sorted = [...rttMs]..sort();
    final median = sorted.isEmpty ? '-' : '${sorted[sorted.length ~/ 2]} ms';
    final worst = sorted.isEmpty ? '-' : '${sorted.last} ms';
    return 'Sendt $sent, svar $received\n'
        'Direkte $directReplies, via relé $relayReplies\n'
        'Svartid median $median, høyest $worst\n'
        'Oppkoblinger $connects, siste tok '
        '${connectTime == null ? '-' : '${connectTime!.inMilliseconds} ms'}';
  }
}
