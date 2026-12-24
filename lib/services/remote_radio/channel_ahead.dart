import 'dart:typed_data';

import '../../connector/meshcore_protocol.dart';

/// The app reads the channels one by one, each a round trip that can take a
/// quarter of a second through a relay. MeshCore Fjernradio answers from
/// memory, so all are asked for with the first, and each answer is handed over
/// when the app gets to it.
class ChannelAhead {
  ChannelAhead({DateTime Function()? now}) : _now = now ?? DateTime.now;

  final DateTime Function() _now;

  /// An answer older than this may have been changed since.
  static const Duration _fresh = Duration(seconds: 15);

  int _total = 0;
  DateTime _started = DateTime(0);
  final Set<int> _coming = {};
  final Map<int, Uint8List> _ready = {};
  int? _wanted;

  void _reset() {
    _coming.clear();
    _ready.clear();
    _wanted = null;
  }

  /// What to send for [frame], and the answer when it is here already.
  (List<Uint8List> send, Uint8List? answer) sending(Uint8List frame) {
    final code = frame.isEmpty ? -1 : frame[0];
    if (code == cmdSetChannel) _reset();
    if (code != cmdGetChannel || frame.length < 2) return ([frame], null);
    if (_now().difference(_started) > _fresh) _reset();
    final index = frame[1];
    final ready = _ready.remove(index);
    if (ready != null) return ([], ready);
    if (_coming.contains(index)) {
      // Asked for again: it got lost, so ask the plain way.
      if (_wanted == index) {
        _reset();
        return ([frame], null);
      }
      _wanted = index;
      return ([], null);
    }
    if (index != 0 || _total < 2) return ([frame], null);
    _reset();
    _started = _now();
    _wanted = 0;
    _coming.addAll([for (var i = 0; i < _total; i++) i]);
    return ([for (var i = 0; i < _total; i++) buildGetChannelFrame(i)], null);
  }

  /// Whether the app should have [payload] now.
  bool receiving(Uint8List payload) {
    final code = payload.isEmpty ? -1 : payload[0];
    if (code == respCodeDeviceInfo) {
      _total = payload.length > 3 ? payload[3] : 0;
    }
    if (code != respCodeChannelInfo || payload.length < 2) return true;
    final index = payload[1];
    if (!_coming.remove(index)) return true;
    if (_wanted == index) {
      _wanted = null;
      return true;
    }
    _ready[index] = payload;
    return false;
  }
}
