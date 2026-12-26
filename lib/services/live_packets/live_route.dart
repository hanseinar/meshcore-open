import 'dart:convert';
import 'dart:typed_data';

import 'package:latlong2/latlong.dart';

import '../../connector/meshcore_protocol.dart';
import '../../connector/raw_packet.dart';

/// A node that packets can start from, pass through or end at.
class LiveNode {
  /// Public key in lowercase hex.
  final String key;
  final LatLng? point;

  /// Repeaters and room servers: only these put their hash in a path.
  final bool relays;

  const LiveNode({
    required this.key,
    required this.point,
    required this.relays,
  });
}

/// Finds nodes by public key, or by the short hash a path holds per hop.
class LiveNodeIndex {
  final Map<String, LatLng?> _points = {};
  final Set<String> _relays = {};

  LiveNodeIndex(Iterable<LiveNode> nodes) {
    for (final node in nodes) {
      _points[node.key] = node.point ?? _points[node.key];
      if (node.relays) _relays.add(node.key);
    }
  }

  bool get isEmpty => _points.isEmpty;

  LatLng? byKey(String key) => _points[key.toLowerCase()];

  /// Null when no relay has this hash, when its position is unknown, or when
  /// several share it: a guess would draw the packet through the wrong place.
  LatLng? byHash(String hash) {
    final prefix = hash.toLowerCase();
    if (prefix.isEmpty) return null;
    String? match;
    for (final key in _relays) {
      if (!key.startsWith(prefix)) continue;
      if (match != null) return null;
      match = key;
    }
    return match == null ? null : _points[match];
  }
}

/// The way one packet went, in order. A null stop is a node whose place is not
/// known; nothing is drawn to or from it.
class LiveRoute {
  final List<LatLng?> stops;

  /// Reported by MeshView rather than heard by the user's own radio.
  final bool internet;

  const LiveRoute._(this.stops, this.internet);

  static LiveRoute? fromStops(List<LatLng?> stops, {required bool internet}) {
    final cleaned = <LatLng?>[];
    for (final stop in stops) {
      // An observer that relays is both the last hop and the receiver.
      if (stop != null && cleaned.isNotEmpty && cleaned.last == stop) continue;
      cleaned.add(stop);
    }
    if (cleaned.every((stop) => stop == null)) return null;
    return LiveRoute._(List.unmodifiable(cleaned), internet);
  }
}

const int _routeTransportFlood = 0;
const int _routeFlood = 1;
const int _payloadTrace = 9;

/// Only flood packets carry the way they came. A direct packet holds the hops
/// that remain, and a trace holds signal values where the hashes would be.
bool _hasTravelledPath(int routeType, int payloadType) =>
    (routeType == _routeFlood || routeType == _routeTransportFlood) &&
    payloadType != _payloadTrace;

/// Route of a packet the user's own radio heard (`PUSH_CODE_LOG_RX_DATA`), or
/// null when nothing in it can be placed on the map.
LiveRoute? liveRouteFromRadio(
  Uint8List frame, {
  required LiveNodeIndex nodes,
  required LatLng? self,
}) {
  if (frame.length < 5 || frame[0] != pushCodeLogRxData) return null;
  try {
    final reader = BufferReader(frame);
    reader.skipBytes(3); // code, SNR, RSSI
    final header = reader.readByte();
    final routeType = header & 0x03;
    final payloadType = (header >> 2) & 0x0F;
    if (!_hasTravelledPath(routeType, payloadType)) return null;
    if (routeType == _routeTransportFlood) reader.skipBytes(4);
    final pathLenRaw = reader.readByte();
    final width = decodePathHashWidth(pathLenRaw);
    final path = _hex(reader.readBytes(decodePathByteLen(pathLenRaw)));
    final payload = reader.readBytes(reader.remaining);
    return LiveRoute.fromStops([
      if (payloadType == payloadTypeADVERT && payload.length >= pubKeySize)
        nodes.byKey(_hex(payload.sublist(0, pubKeySize))),
      for (var i = 0; i < path.length; i += width * 2)
        nodes.byHash(path.substring(i, i + width * 2)),
      self,
    ], internet: false);
  } catch (_) {
    return null;
  }
}

/// Route of one observation in MeshView's live stream, or null for anything
/// else (heartbeats, packets without a travelled path, unknown places).
LiveRoute? liveRouteFromMeshview(
  String message, {
  required LiveNodeIndex nodes,
}) {
  try {
    final json = jsonDecode(message);
    if (json is! Map || json['type'] != 'packet') return null;
    final data = json['data'];
    if (data is! Map) return null;
    final routeType = data['route_type'];
    final payloadType = data['payload_type'];
    if (routeType is! int || payloadType is! int) return null;
    if (!_hasTravelledPath(routeType, payloadType)) return null;

    final hashes = _list(data['path_json']);
    final resolved = _list(data['resolved_path']);
    final sender = payloadType == payloadTypeADVERT
        ? _map(data['decoded_json'])['pubKey']
        : null;
    final observer = data['observer_id'];
    return LiveRoute.fromStops([
      if (sender is String) nodes.byKey(sender),
      for (var i = 0; i < hashes.length; i++)
        // MeshView names the repeater when it knows which one it was.
        if (resolved.length == hashes.length && resolved[i] is String)
          nodes.byKey(resolved[i] as String)
        else
          nodes.byHash('${hashes[i]}'),
      if (observer is String) nodes.byKey(observer),
    ], internet: true);
  } catch (_) {
    return null;
  }
}

/// Nodes from MeshView's `/api/nodes`.
LiveNodeIndex meshviewNodeIndex(String body) {
  final json = jsonDecode(body) as Map<String, dynamic>;
  return LiveNodeIndex([
    for (final item in json['nodes'] as List? ?? const [])
      if (item is Map && item['public_key'] is String)
        LiveNode(
          key: (item['public_key'] as String).toLowerCase(),
          point: _point(item['lat'], item['lon']),
          relays: item['role'] == 'repeater' || item['role'] == 'room',
        ),
  ]);
}

LatLng? _point(Object? lat, Object? lon) {
  if (lat is! num || lon is! num) return null;
  if (lat == 0 && lon == 0) return null;
  if (lat.abs() > 90 || lon.abs() > 180) return null;
  return LatLng(lat.toDouble(), lon.toDouble());
}

List<dynamic> _list(Object? value) {
  final decoded = value is String && value.isNotEmpty
      ? jsonDecode(value)
      : value;
  return decoded is List ? decoded : const [];
}

Map<dynamic, dynamic> _map(Object? value) {
  final decoded = value is String && value.isNotEmpty
      ? jsonDecode(value)
      : value;
  return decoded is Map ? decoded : const {};
}

String _hex(Uint8List bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
