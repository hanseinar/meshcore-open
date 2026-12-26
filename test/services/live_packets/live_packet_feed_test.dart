import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:meshcore_open/services/live_packets/live_packet_feed.dart';
import 'package:meshcore_open/services/live_packets/live_route.dart';

final _key = 'da4d${'0' * 60}';

void main() {
  late StreamController<Uint8List> radio;
  late StreamController<dynamic> socket;
  late String address;
  late int opened;
  late int closed;
  late int status;
  late LivePacketFeed feed;
  late List<LiveRoute> routes;

  setUp(() {
    radio = StreamController.broadcast();
    opened = 0;
    closed = 0;
    status = 200;
    routes = [];
    feed = LivePacketFeed(
      radioFrames: radio.stream,
      radioNodes: () => LiveNodeIndex([]),
      selfPosition: () => const LatLng(59, 6),
      newClient: () => MockClient(
        (_) async => http.Response(
          jsonEncode({
            'nodes': [
              {'public_key': _key, 'role': 'repeater', 'lat': 59.1, 'lon': 6},
            ],
          }),
          status,
        ),
      ),
      openSocket: (uri, {required onOpen}) async {
        address = '$uri';
        opened++;
        onOpen(() => closed++);
        socket = StreamController();
        return socket.stream;
      },
    );
    feed.routes.listen(routes.add);
  });

  tearDown(() => feed.dispose());

  final packet = jsonEncode({
    'type': 'packet',
    'data': {'route_type': 1, 'payload_type': 5, 'path_json': '["DA4D"]'},
  });
  final frame = Uint8List.fromList([0x88, 0, 0, 0x15, 0, 1, 2, 3]);

  testWidgets('connects to nothing until asked', (tester) async {
    radio.add(frame);
    await tester.pump(const Duration(minutes: 5));
    expect(routes, isEmpty);
    expect(opened, 0);
  });

  testWidgets('radio alone never goes online', (tester) async {
    feed.update(radio: true, internet: false);
    radio.add(frame);
    await tester.pump(const Duration(seconds: 1));
    expect(routes.single.internet, isFalse);
    expect(opened, 0);
  });

  testWidgets('reads MeshView and closes the socket when turned off', (
    tester,
  ) async {
    feed.update(radio: false, internet: true);
    await tester.pump(const Duration(seconds: 1));
    socket.add(packet);
    await tester.pump(const Duration(seconds: 1));
    expect(routes.single.internet, isTrue);
    expect(address, 'wss://meshview.info-web.no/ws');

    feed.update(radio: false, internet: false);
    expect(closed, 1);
    await tester.pump(const Duration(minutes: 5));
    expect(opened, 1);
  });

  testWidgets('says when MeshView is gone, and comes back', (tester) async {
    status = 502;
    feed.update(radio: false, internet: true);
    await tester.pump(const Duration(seconds: 1));
    expect(feed.internetFailed, isTrue);
    expect(opened, 0);

    status = 200;
    await tester.pump(const Duration(seconds: 6));
    await tester.pump(const Duration(seconds: 1));
    expect(opened, 1);
    expect(feed.internetFailed, isFalse);

    unawaited(socket.close());
    await tester.pump(const Duration(seconds: 1));
    expect(feed.internetFailed, isTrue);
    feed.update(radio: false, internet: false);
    expect(feed.internetFailed, isFalse);
  });
}
