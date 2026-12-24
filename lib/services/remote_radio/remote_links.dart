import 'dart:async';

import 'package:flutter/foundation.dart';

import '../app_debug_log_service.dart';
import 'remote_endpoint.dart';
import 'remote_pipe.dart';
import 'remote_radio_models.dart';
import 'remote_radio_store.dart';

/// Dials a PC; replaced in tests.
abstract class RemoteDialer {
  Future<RemoteConnection> connect(String id, String? relayUrl);
  Future<void> close();
}

class _Dialer implements RemoteDialer {
  _Dialer(this._endpoint);

  final RemoteEndpoint _endpoint;

  @override
  Future<RemoteConnection> connect(String id, String? relayUrl) =>
      _endpoint.connect(id, relayUrl);

  @override
  Future<void> close() => _endpoint.close();
}

/// LA8DKA fork: this phone's connections to PCs at home, one for each. The
/// radio in use and every question about radios share it, so changing radio
/// needs no new connection. A second endpoint with the same key would also
/// push the first one off its relay.
class RemoteLinks {
  RemoteLinks({
    Future<RemoteDialer> Function()? bind,
    Future<String> Function()? network,
  }) : _bind = bind ?? _iroh,
       _network = network ?? RemoteEndpoint.network;

  static RemoteLinks instance = RemoteLinks();

  static Future<RemoteDialer> _iroh() async => _Dialer(
    await RemoteEndpoint.bind(await RemoteRadioStore().phoneSecret()),
  );

  final Future<RemoteDialer> Function() _bind;
  final Future<String> Function() _network;
  final RemoteRadioStore _store = RemoteRadioStore();

  /// Why the radio in use can't be reached now. Null when it can.
  final ValueNotifier<RemoteRadioError?> problem = ValueNotifier(null);

  AppDebugLogService? log;

  Future<RemoteDialer>? _dialer;
  final Map<String, RemoteConnection> _connections = {};
  final Map<String, Future<RemoteConnection>> _dialing = {};
  final Map<String, DateTime> _answered = {};

  /// PCs whose radio is in use now. A PC with the older program has only that
  /// one stream, and must not be asked anything meanwhile.
  final Map<String, int> _radios = {};
  int _inUse = 0;
  Timer? _idle;

  static const Duration _answer = Duration(seconds: 15);

  /// A connection that lives, answers a small question at once.
  static const Duration _alive = Duration(seconds: 5);

  static const Duration _justAnswered = Duration(seconds: 3);

  /// Reading the PIN, pairing and the first contact take time.
  static const Duration _adding = Duration(seconds: 100);
  static const Duration _finding = Duration(seconds: 25);
  static const Duration _checking = Duration(seconds: 25);
  static const Duration _idleTime = Duration(seconds: 30);

  static const Duration _look = Duration(seconds: 3);

  /// Without a word from the radio for this long, the PC is asked whether it
  /// is still there.
  static const Duration _quiet = Duration(seconds: 20);

  Timer? _watch;
  bool _looking = false;
  String? _lastNetwork;
  DateTime _heard = DateTime.now();

  /// The PC with its radios as they are now, saved for next time.
  Future<RemotePc> refresh(RemotePc pc) =>
      _using(() async => (await _connection(pc)).$2);

  /// The stream of a radio, ready for radio data.
  Future<RemotePipe> openRadio(RemotePc pc, String? radioId) async {
    _hold();
    RemotePipe? pipe;
    try {
      var (connection, known) = await _connection(pc);
      if (known.radios == null) {
        // The older program took the question for a phone that wants the
        // radio, and has one stream for each connection.
        await _drop(pc.id);
        connection = await _dial(pc);
      }
      pipe = connection.open();
      await askForRadio(pipe, null, radio: radioId).timeout(_answer);
      problem.value = null;
      _radios.update(pc.id, (n) => n + 1, ifAbsent: () => 1);
      _heard = DateTime.now();
      if (known.radios != null) {
        _lastNetwork = null;
        _watch ??= Timer.periodic(_look, (_) => unawaited(_lookAfter()));
      }
      return _RadioPipe(pipe, () => _heard = DateTime.now(), () {
        final left = _radios[pc.id]! - 1;
        left == 0 ? _radios.remove(pc.id) : _radios[pc.id] = left;
        if (_radios.isEmpty) {
          _watch?.cancel();
          _watch = null;
        }
        if (known.radios == null && left == 0) unawaited(_drop(pc.id));
        _release();
      });
    } catch (error) {
      unawaited(pipe?.close());
      _release();
      final known = _asRemote(error);
      problem.value = known.error;
      throw known;
    }
  }

  /// When the phone moves from Wi-Fi to the mobile network, the connection
  /// looks fine for a long time after it is dead. Finds out within seconds,
  /// and cuts it, so the app connects again by itself.
  Future<void> _lookAfter() async {
    if (_looking) return;
    _looking = true;
    try {
      final now = await _network();
      final moved = _lastNetwork != null && now != _lastNetwork;
      _lastNetwork = now;
      final quiet = DateTime.now().difference(_heard) > _quiet;
      if (!moved && !quiet) return;
      for (final id in [..._radios.keys]) {
        final connection = _connections[id];
        if (connection == null || (_store.pc(id)?.radios) == null) continue;
        try {
          await _talk(connection, {'do': 'list'}, _alive);
          _heard = DateTime.now();
        } on RemoteRadioException {
          rethrow;
        } catch (_) {
          log?.info('Remote connection died, connecting again', tag: 'TCP');
          if (identical(_connections[id], connection)) await _drop(id);
        }
      }
    } on RemoteRadioException {
      // The PC answers. What it says is told where the radio is used.
    } finally {
      _looking = false;
    }
  }

  /// Throws unless the radio answers, without disturbing the one in use.
  Future<void> check(RemotePc pc, String radioId) =>
      _ask(pc, {'do': 'check', 'radio': radioId}, _checking);

  /// Radios near the PC that it does not share yet.
  Future<List<FoundRadio>> find(RemotePc pc) async {
    final answer = await _ask(pc, {'do': 'find'}, _finding);
    final found = answer['found'];
    return found is List
        ? found.map(FoundRadio.fromJson).nonNulls.toList()
        : [];
  }

  /// Returns the new radio's ID.
  Future<String> add(RemotePc pc, FoundRadio radio, {String? pin}) async {
    final answer = await _ask(pc, {
      'do': 'add',
      'kind': radio.kind,
      'address': radio.address,
      'pin': ?pin,
    }, _adding);
    await _saveRadios(pc, answer);
    return answer['radio'] as String;
  }

  Future<void> rename(RemotePc pc, String radioId, String name) async =>
      _saveRadios(
        pc,
        await _ask(pc, {
          'do': 'rename',
          'radio': radioId,
          'name': name,
        }, _answer),
      );

  Future<void> remove(RemotePc pc, String radioId) async => _saveRadios(
    pc,
    await _ask(pc, {'do': 'remove', 'radio': radioId}, _answer),
  );

  /// Lets go of a PC that is no longer on the list.
  Future<void> forget(String pcId) => _drop(pcId);

  Future<RemotePc> _saveRadios(
    RemotePc pc,
    Map<Object?, Object?> answer,
  ) async {
    final name = answer['name'];
    final fresh = pc.copyWith(
      name: name is String && name.isNotEmpty ? name : null,
      radios: RemoteRadio.listFrom(answer['radios']),
    );
    // Forgotten while it answered: then it stays forgotten.
    if (_store.pc(pc.id) != null) await _store.savePc(fresh);
    _answered[pc.id] = DateTime.now();
    return fresh;
  }

  Future<Map<Object?, Object?>> _ask(
    RemotePc pc,
    Map<String, Object?> question,
    Duration limit,
  ) => _using(() async {
    final (connection, known) = await _connection(pc);
    if (known.radios == null) {
      throw const RemoteRadioException(RemoteRadioError.bad);
    }
    return _talk(connection, question, limit);
  });

  static Future<Map<Object?, Object?>> _talk(
    RemoteConnection connection,
    Map<String, Object?> question,
    Duration limit,
  ) async {
    final pipe = connection.open();
    try {
      return await askRemote(pipe, {'v': 1, ...question}).timeout(limit);
    } finally {
      unawaited(pipe.close());
    }
  }

  /// A connection that has just answered, and the PC as it told about itself.
  /// After a change of network the old one may look fine and be dead.
  Future<(RemoteConnection, RemotePc)> _connection(RemotePc asked) async {
    // Whoever asks may hold a copy from before the last answer.
    final pc = _store.pc(asked.id) ?? asked;
    final old = _connections[pc.id];
    if (old != null && !old.isClosed) {
      final inUse = _radios.containsKey(pc.id);
      if (inUse && pc.radios == null) return (old, pc);
      final answered = _answered[pc.id];
      if (answered != null &&
          DateTime.now().difference(answered) < _justAnswered) {
        return (old, pc);
      }
      try {
        // Busy with a radio it may be slow, and is worth waiting for.
        final answer = await _talk(old, {
          'do': 'list',
        }, inUse ? _answer : _alive);
        return (old, await _saveRadios(pc, answer));
      } on RemoteRadioException {
        rethrow;
      } catch (error) {
        log?.warn('Remote connection was dead: $error', tag: 'TCP');
      }
    }
    if (identical(_connections[pc.id], old)) await _drop(pc.id);
    final connection = await _dial(pc);
    final token = RemoteRadioStore.pendingTokens[pc.id];
    final answer = await _talk(connection, {
      'do': 'list',
      'token': ?token,
    }, _answer);
    RemoteRadioStore.pendingTokens.remove(pc.id);
    return (connection, await _saveRadios(pc, answer));
  }

  Future<RemoteConnection> _dial(RemotePc pc) {
    final known = _connections[pc.id];
    if (known != null && !known.isClosed) return Future.value(known);
    return _dialing[pc.id] ??= () async {
      try {
        final dialer = await (_dialer ??= _bind());
        final connection = await dialer
            .connect(pc.id, pc.relayUrl)
            .timeout(_answer);
        return _connections[pc.id] = connection;
      } catch (_) {
        await _closeEndpointIfUnused();
        rethrow;
      } finally {
        unawaited(_dialing.remove(pc.id));
      }
    }();
  }

  Future<void> _drop(String pcId) async {
    _answered.remove(pcId);
    await _connections.remove(pcId)?.close();
    await _closeEndpointIfUnused();
  }

  /// A new endpoint next time: this one may hold sockets from a network the
  /// phone has left.
  Future<void> _closeEndpointIfUnused() async {
    if (_connections.isNotEmpty) return;
    final dialer = _dialer;
    _dialer = null;
    // Closing waits for the network; nothing here depends on it.
    dialer?.then((d) => d.close()).ignore();
  }

  Future<T> _using<T>(Future<T> Function() work) async {
    _hold();
    try {
      return await work();
    } catch (error) {
      throw _asRemote(error);
    } finally {
      _release();
    }
  }

  RemoteRadioException _asRemote(Object error) {
    if (error is RemoteRadioException) return error;
    log?.warn('Remote radio: $error', tag: 'TCP');
    return const RemoteRadioException(RemoteRadioError.unreachable);
  }

  void _hold() {
    _inUse++;
    _idle?.cancel();
  }

  void _release() {
    if (--_inUse > 0) return;
    _idle?.cancel();
    _idle = Timer(_idleTime, close);
  }

  /// Lets go of every PC.
  Future<void> close() async {
    _idle?.cancel();
    for (final id in [..._connections.keys]) {
      await _drop(id);
    }
    await _closeEndpointIfUnused();
  }
}

class _RadioPipe implements RemotePipe {
  _RadioPipe(this._pipe, this.onHeard, this.onClose);

  final RemotePipe _pipe;
  final VoidCallback onHeard;
  final VoidCallback onClose;
  bool _closed = false;

  @override
  String get peerId => _pipe.peerId;

  @override
  RemoteRoute? get route => _pipe.route;

  @override
  Future<Uint8List?> read() async {
    final data = await _pipe.read();
    onHeard();
    return data;
  }

  @override
  Future<Uint8List> readExact(int length) => _pipe.readExact(length);

  @override
  Future<void> write(Uint8List data) => _pipe.write(data);

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    await _pipe.close();
    onClose();
  }

  @override
  Future<void> closeAfterWrite() => close();
}
