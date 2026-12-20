import 'dart:async';

import 'package:flutter/foundation.dart';

import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart';
import '../models/contact.dart';
import '../models/path_selection.dart';
import '../models/remote_node_stats.dart';
import 'repeater_command_service.dart';
import 'repeater_timing_tuner.dart';

/// One binary request in flight: the reply is matched by the tag the
/// firmware returns in RESP_CODE_SENT. The wait is stretched to twice the
/// firmware's own estimate plus 3 s when that is longer (as MeshNO does).
class _PendingReply<T> {
  _PendingReply(this.baseTimeoutMs) {
    _arm(baseTimeoutMs);
  }

  final int baseTimeoutMs;
  final Completer<T> completer = Completer<T>();
  final Stopwatch _since = Stopwatch()..start();
  bool awaitingSent = true;
  Uint8List? tag;
  Timer? _timer;

  void _arm(int totalMs) {
    _timer?.cancel();
    final left = totalMs - _since.elapsedMilliseconds;
    _timer = Timer(Duration(milliseconds: left < 0 ? 0 : left), () {
      if (!completer.isCompleted) {
        completer.completeError(TimeoutException('No reply'));
      }
    });
  }

  void sent(Uint8List frameTag, int estimateMs) {
    awaitingSent = false;
    tag = frameTag;
    final stretched = estimateMs * 2 + 3000;
    if (stretched > baseTimeoutMs) _arm(stretched);
  }

  void complete(T value) {
    _timer?.cancel();
    if (!completer.isCompleted) completer.complete(value);
  }

  void cancel() => _timer?.cancel();

  void abort() {
    _timer?.cancel();
    if (!completer.isCompleted) {
      completer.completeError(StateError('Closed'));
    }
  }
}

/// [RepeaterTuneLink] over the connected companion: CLI lines through
/// [RepeaterCommandService], the neighbour table and status as binary
/// requests.
class ConnectorTuneLink implements RepeaterTuneLink {
  ConnectorTuneLink(this._connector, Contact repeater)
    : _key = repeater.publicKeyHex,
      _fallback = repeater,
      _commands = RepeaterCommandService(_connector) {
    _frames = _connector.receivedFrames.listen(_onFrame);
    _sent = _connector.sentReplies.listen(_onSent);
  }

  static const int prefixLength = 4;
  // Firmware packs results into a 130-byte buffer (simple_repeater/MyMesh.cpp).
  static const int pageSize = 130 ~/ (prefixLength + 5);

  final MeshCoreConnector _connector;
  final String _key;
  final Contact _fallback;
  final RepeaterCommandService _commands;
  StreamSubscription<Uint8List>? _frames;
  StreamSubscription<({int? commandCode, Uint8List frame})>? _sent;
  _PendingReply<Uint8List>? _table;

  /// Tags of earlier tries of the page being read, and a reply to one of
  /// them that came while no try was waiting.
  int? _tableOffset;
  final List<Uint8List> _earlierTags = [];
  Uint8List? _lateTable;
  _PendingReply<int>? _status;

  Contact get _repeater {
    for (final c in _connector.contacts) {
      if (c.publicKeyHex == _key) return c;
    }
    return _fallback;
  }

  @override
  int get hops {
    final selection = resolvePathSelection(_repeater);
    return selection.useFlood ? -1 : selection.hopCount;
  }

  @override
  int timeoutMs({required bool flood}) =>
      _timeout(flood ? -1 : hops, maxFrameSize);

  int _timeout(int pathLength, int bytes) {
    final ms = _connector.calculateTimeout(
      pathLength: pathLength,
      messageBytes: bytes,
    );
    return ms < minRequestTimeoutMs ? minRequestTimeoutMs : ms;
  }

  Future<PathSelection> _select(bool flood) async {
    if (!flood) return _connector.preparePathForContactSend(_repeater);
    await _connector.clearContactPath(_repeater);
    return const PathSelection(pathBytes: [], hopCount: -1, useFlood: true);
  }

  bool _fromRepeater(Uint8List prefix) {
    final key = _repeater.publicKey;
    if (prefix.length < 6 || key.length < 6) return false;
    for (var i = 0; i < 6; i++) {
      if (prefix[i] != key[i]) return false;
    }
    return true;
  }

  /// The neighbour table request's SENT carries the tag its reply will have.
  /// Only a SENT for a binary request is taken, so a direct message or a
  /// status request sent meanwhile cannot hand the table the wrong tag.
  void _onSent(({int? commandCode, Uint8List frame}) reply) {
    if (reply.commandCode != null && reply.commandCode != cmdSendBinaryReq) {
      return;
    }
    final frame = reply.frame;
    final pending = _table;
    if (pending == null || !pending.awaitingSent || frame.length < 10) return;
    final view = ByteData.sublistView(frame);
    pending.sent(
      Uint8List.fromList(frame.sublist(2, 6)),
      view.getUint32(6, Endian.little),
    );
  }

  void _onFrame(Uint8List frame) {
    if (frame.isEmpty) return;
    switch (frame[0]) {
      case respCodeContactMsgRecv:
      case respCodeContactMsgRecvV3:
        {
          final parsed = parseContactMessageText(frame);
          if (parsed == null || !_fromRepeater(parsed.senderPrefix)) return;
          _commands.handleResponse(_repeater, parsed.text);
        }
      case pushCodeBinaryResponse:
        {
          if (frame.length < 6) return;
          final frameTag = frame.sublist(2, 6);
          final data = Uint8List.fromList(frame.sublist(6));
          final pending = _table;
          final tag = pending?.tag;
          if (pending != null && tag != null && listEquals(frameTag, tag)) {
            pending.complete(data);
            return;
          }
          // A late reply to an earlier try of the same page counts too.
          if (!_earlierTags.any((t) => listEquals(frameTag, t))) return;
          if (pending != null) {
            pending.complete(data);
          } else {
            _lateTable = data;
          }
        }
      case pushCodeStatusResponse:
        {
          final pending = _status;
          if (pending == null || frame.length < 8) return;
          if (!_fromRepeater(frame.sublist(2, 8))) return;
          final stats = RemoteNodeStats.tryParse(frame, isRoom: false);
          if (stats != null) pending.complete(stats.uptimeSecs);
        }
    }
  }

  @override
  Future<String> cli(String command, {required bool flood}) {
    return _commands.sendCommand(
      _repeater,
      command,
      retries: 1,
      forceFlood: flood,
      minTimeoutMs: minRequestTimeoutMs,
    );
  }

  @override
  Future<NeighbourPage> neighbours(int offset, {required bool flood}) async {
    if (_tableOffset != offset) {
      _tableOffset = offset;
      _earlierTags.clear();
      _lateTable = null;
    }
    final waiting = _lateTable;
    _lateTable = null;
    if (waiting != null) {
      final page = NeighbourPage.tryParse(waiting, prefixLength);
      if (page != null) {
        _earlierTags.clear();
        return page;
      }
    }
    final repeater = _repeater;
    final selection = await _select(flood);
    final frame = buildSendBinaryReq(
      repeater.publicKey,
      // [version][count][offset u16][order by][prefix length]
      payload: Uint8List.fromList([
        reqTypeGetNeighbors,
        0x00,
        pageSize,
        offset & 0xFF,
        (offset >> 8) & 0xFF,
        0x00,
        prefixLength,
      ]),
    );
    // The reply is the longest the repeater sends (up to 134 bytes), so it
    // gets the wait of a full-size frame.
    final pending = _PendingReply<Uint8List>(
      _timeout(selection.useFlood ? -1 : selection.hopCount, maxFrameSize),
    );
    _table = pending;
    var ok = false;
    try {
      await _connector.sendFrame(frame);
      final data = await pending.completer.future;
      final page = NeighbourPage.tryParse(data, prefixLength);
      if (page == null) throw const FormatException('Neighbour reply');
      _connector.recordRepeaterPathResult(repeater, selection, true, null);
      ok = true;
      return page;
    } catch (_) {
      _connector.recordRepeaterPathResult(repeater, selection, false, null);
      rethrow;
    } finally {
      pending.cancel();
      if (identical(_table, pending)) _table = null;
      final tag = pending.tag;
      if (ok) {
        _earlierTags.clear();
      } else if (tag != null) {
        _earlierTags.add(tag);
      }
    }
  }

  @override
  Future<int> uptimeSecs({required bool flood}) async {
    final repeater = _repeater;
    final selection = await _select(flood);
    final frame = buildSendStatusRequestFrame(repeater.publicKey);
    final pending = _PendingReply<int>(
      _timeout(selection.useFlood ? -1 : selection.hopCount, maxFrameSize),
    );
    _status = pending;
    try {
      await _connector.sendFrame(frame);
      final uptime = await pending.completer.future;
      _connector.recordRepeaterPathResult(repeater, selection, true, null);
      return uptime;
    } catch (_) {
      _connector.recordRepeaterPathResult(repeater, selection, false, null);
      rethrow;
    } finally {
      pending.cancel();
      if (identical(_status, pending)) _status = null;
    }
  }

  void dispose() {
    _frames?.cancel();
    _sent?.cancel();
    _table?.abort();
    _status?.abort();
    _commands.dispose();
  }
}
