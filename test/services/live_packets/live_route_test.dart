import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:meshcore_open/services/live_packets/live_route.dart';

const _a = LatLng(59.0, 6.0);
const _b = LatLng(59.1, 6.1);
const _me = LatLng(59.2, 6.2);

final _keyA = 'da4d${'0' * 60}';
final _keyB = '1dfb${'0' * 60}';

LiveNodeIndex _index([List<LiveNode> extra = const []]) => LiveNodeIndex([
  LiveNode(key: _keyA, point: _a, relays: true),
  LiveNode(key: _keyB, point: _b, relays: true),
  ...extra,
]);

/// `PUSH_CODE_LOG_RX_DATA` with 2-byte path hashes.
Uint8List _frame({
  int routeType = 1,
  int payloadType = 5,
  List<int> path = const [0xDA, 0x4D, 0x1D, 0xFB],
  List<int> payload = const [1, 2, 3],
}) => Uint8List.fromList([
  0x88,
  40,
  200,
  (payloadType << 2) | routeType,
  if (routeType == 0) ...[1, 2, 3, 4],
  0x40 | (path.length ~/ 2),
  ...path,
  ...payload,
]);

void main() {
  group('from the radio', () {
    test('goes through each repeater and ends at the user', () {
      for (final routeType in [0, 1]) {
        final route = liveRouteFromRadio(
          _frame(routeType: routeType),
          nodes: _index(),
          self: _me,
        )!;
        expect(route.stops, [_a, _b, _me]);
        expect(route.internet, isFalse);
      }
    });

    test('an advert starts at its sender', () {
      final sender = List.filled(32, 0xEE);
      final route = liveRouteFromRadio(
        _frame(payloadType: 4, path: const [0xDA, 0x4D], payload: sender),
        nodes: _index([
          LiveNode(key: 'ee' * 32, point: const LatLng(58, 6), relays: false),
        ]),
        self: _me,
      )!;
      expect(route.stops, [const LatLng(58, 6), _a, _me]);
    });

    test('a hash two repeaters share is left open, not guessed', () {
      final route = liveRouteFromRadio(
        _frame(),
        nodes: _index([
          LiveNode(key: 'da4d${'1' * 60}', point: null, relays: true),
        ]),
        self: _me,
      )!;
      expect(route.stops, [null, _b, _me]);
    });

    test('direct packets, traces and broken frames give nothing', () {
      for (final frame in [
        _frame(routeType: 2),
        _frame(routeType: 3),
        _frame(payloadType: 9),
        Uint8List.fromList([0x88, 1, 2, 0x15, 0x45, 1]),
        Uint8List.fromList([0x80, 1, 2, 3, 4, 5]),
      ]) {
        expect(liveRouteFromRadio(frame, nodes: _index(), self: _me), isNull);
      }
    });

    test('nothing to draw without any known place', () {
      expect(
        liveRouteFromRadio(_frame(), nodes: LiveNodeIndex([]), self: null),
        isNull,
      );
    });
  });

  group('from MeshView', () {
    // Trimmed from a real packet in Rogaland.
    String message({Object? resolved, int routeType = 0}) => jsonEncode({
      'type': 'packet',
      'data': {
        'route_type': routeType,
        'payload_type': 0,
        'path_json': '["DA4D","1DFB"]',
        'resolved_path': ?resolved,
        'decoded_json': '{"type":"REQ"}',
        'observer_id': '497627CC${'0' * 56}',
      },
    });
    final nodes = _index([
      LiveNode(key: '497627cc${'0' * 56}', point: _me, relays: false),
    ]);

    test('uses the repeaters MeshView resolved, then the observer', () {
      final route = liveRouteFromMeshview(
        message(resolved: [_keyA, null]),
        nodes: nodes,
      )!;
      expect(route.stops, [_a, _b, _me]);
      expect(route.internet, isTrue);
    });

    test('falls back to the path hashes', () {
      expect(liveRouteFromMeshview(message(), nodes: nodes)!.stops, [
        _a,
        _b,
        _me,
      ]);
    });

    test('ignores heartbeats, direct packets and rubbish', () {
      for (final text in [
        '{"type":"heartbeat"}',
        message(routeType: 2),
        'rubbish',
        '[]',
      ]) {
        expect(liveRouteFromMeshview(text, nodes: nodes), isNull);
      }
    });

    test('reads the node list, without nodes at 0,0', () {
      final index = meshviewNodeIndex(
        jsonEncode({
          'nodes': [
            {'public_key': _keyA, 'role': 'repeater', 'lat': 59.0, 'lon': 6.0},
            {'public_key': _keyB, 'role': 'repeater', 'lat': 0, 'lon': 0},
            {'public_key': 'cc' * 32, 'role': 'companion'},
          ],
        }),
      );
      expect(index.byHash('DA4D'), _a);
      expect(index.byHash('1dfb'), isNull);
      expect(index.byHash('cc'), isNull);
    });
  });
}
