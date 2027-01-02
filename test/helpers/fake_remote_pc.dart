import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:meshcore_open/services/remote_radio/remote_links.dart';
import 'package:meshcore_open/services/remote_radio/remote_pipe.dart';
import 'package:meshcore_open/services/usb_serial_frame_codec.dart';

/// A PC with MeshCore Fjernradio, in memory. Answers as src/remote.rs there.
class FakeRemotePc implements RemoteDialer {
  FakeRemotePc({this.name = 'ham-991a', this.old = false});

  final String name;

  /// A program from before 0.6.0: no list, one stream for each connection.
  final bool old;

  /// Name and whether it answers, by ID.
  final Map<String, (String, bool)> radios = {};
  final List<Map<String, Object?>> found = [];

  /// What the radio does with a command; without it, data is echoed.
  void Function(Uint8List command, void Function(Uint8List) reply)? onCommand;

  bool reachable = true;
  int dials = 0;
  int endpointsClosed = 0;
  final List<Map<Object?, Object?>> asked = [];
  final List<FakeConnection> connections = [];

  /// Radio IDs in use now, null for an unnamed one.
  final List<String?> inUse = [];

  /// The phone's network; change it to move the phone.
  String network = 'wifi';

  RemoteLinks links() =>
      RemoteLinks(bind: () async => this, network: () async => network);

  @override
  Future<RemoteConnection> connect(String id, String? relayUrl) async {
    dials++;
    if (!reachable) throw StateError('no answer');
    connections.add(FakeConnection(this));
    return connections.last;
  }

  @override
  Future<void> close() async => endpointsClosed++;

  Map<String, Object?> _list() => {
    'name': name,
    'radios': [
      for (final MapEntry(:key, :value) in radios.entries)
        {'id': key, 'name': value.$1, 'kind': 'bluetooth', 'up': value.$2},
    ],
  };

  Map<String, Object?> _answer(Map<Object?, Object?> ask) {
    final id = ask['radio'];
    switch (ask['do']) {
      case 'list':
        return _list();
      case 'find':
        return {'found': found, 'bluetooth': true};
      case 'check':
        if (!radios.containsKey(id)) return {'error': 'gone'};
        return radios[id]!.$2 ? {} : {'error': 'radio'};
      case 'add':
        if (ask['kind'] == 'bluetooth' && ask['pin'] != '123456') {
          return {'error': 'pin'};
        }
        final address = ask['address']! as String;
        final radio = found.where((f) => f['address'] == address).firstOrNull;
        found.remove(radio);
        radios['id-$address'] = (radio?['name'] as String? ?? address, true);
        return {..._list(), 'radio': 'id-$address'};
      case 'rename':
        radios[id! as String] = (ask['name']! as String, radios[id]!.$2);
        return _list();
      case 'remove':
        radios.remove(id);
        return _list();
    }
    return {'error': 'bad'};
  }
}

class FakeConnection implements RemoteConnection {
  FakeConnection(this.pc);

  final FakeRemotePc pc;
  final List<RemotePipe> streams = [];

  /// Looks open, but nothing comes through any more.
  bool dead = false;

  @override
  bool isClosed = false;

  @override
  RemotePipe open() {
    final stream = _Stream(this);
    streams.add(stream);
    return stream;
  }

  @override
  Future<void> close() async {
    isClosed = true;
    for (final stream in streams) {
      await stream.close();
    }
  }
}

class _Stream implements RemotePipe {
  _Stream(this.connection);

  final FakeConnection connection;
  final List<int> _toPhone = [];
  final UsbSerialFrameDecoder _commands = UsbSerialFrameDecoder();
  Completer<void> _news = Completer<void>();
  bool _ended = false;
  bool _greeted = false;
  String? _radio;
  bool _inUse = false;

  FakeRemotePc get _pc => connection.pc;

  void _end() {
    _ended = true;
    if (_inUse) _pc.inUse.remove(_radio);
    _inUse = false;
    if (!_news.isCompleted) _news.complete();
  }

  void _send(List<int> data) {
    _toPhone.addAll(data);
    if (!_news.isCompleted) _news.complete();
  }

  @override
  String get peerId => 'pc';

  @override
  RemoteRoute? get route => null;

  @override
  Future<void> write(Uint8List data) async {
    if (_ended) throw StateError('closed');
    if (connection.dead) return;
    final onCommand = _pc.onCommand;
    if (_greeted && onCommand != null) {
      for (final packet in _commands.ingest(data)) {
        onCommand(packet.payload, (reply) {
          if (_ended) return;
          _send([0x3e, reply.length & 0xff, reply.length >> 8, ...reply]);
        });
      }
      return;
    }
    // Radio data comes back as it was sent, from the radio.
    if (_greeted) return _send([0x3e, ...data.skip(1)]);
    _greeted = true;
    final ask = jsonDecode(utf8.decode(data.sublist(2))) as Map;
    _pc.asked.add(ask);
    final Map<String, Object?> answer;
    if (ask['do'] != null && !_pc.old) {
      answer = _pc._answer(ask);
    } else if (_pc.old && connection.streams.first != this) {
      return; // Never looked at.
    } else {
      _radio = ask['radio'] as String?;
      answer = _pc.old || _pc.radios[_radio]?.$2 == true
          ? {}
          : {'error': _pc.radios.containsKey(_radio) ? 'radio' : 'gone'};
      if (answer.isEmpty) {
        _inUse = true;
        _pc.inUse.add(_radio);
      }
    }
    if (answer['error'] == null) answer['ok'] = true;
    final body = utf8.encode(jsonEncode(answer));
    _send([body.length >> 8, body.length & 0xff, ...body]);
  }

  @override
  Future<Uint8List?> read() async {
    while (_toPhone.isEmpty) {
      if (_ended) return null;
      await _news.future;
      _news = Completer<void>();
    }
    final data = Uint8List.fromList(_toPhone);
    _toPhone.clear();
    return data;
  }

  @override
  Future<Uint8List> readExact(int length) async {
    while (_toPhone.length < length) {
      if (_ended) throw StateError('closed');
      await _news.future;
      _news = Completer<void>();
    }
    final data = Uint8List.fromList(_toPhone.sublist(0, length));
    _toPhone.removeRange(0, length);
    return data;
  }

  @override
  Future<void> close() async => _end();

  @override
  Future<void> closeAfterWrite() => close();
}
