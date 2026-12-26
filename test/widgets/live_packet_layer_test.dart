import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:meshcore_open/services/live_packets/live_route.dart';
import 'package:meshcore_open/widgets/live_packet_layer.dart';

void main() {
  late StreamController<LiveRoute> routes;

  LiveRoute route() => LiveRoute.fromStops([
    const LatLng(59, 6),
    null,
    const LatLng(59.1, 6),
    const LatLng(59.1, 6.2),
  ], internet: false)!;

  Future<LivePacketLayerState> pumpLayer(WidgetTester tester) async {
    routes = StreamController.broadcast();
    addTearDown(routes.close);
    await tester.pumpWidget(
      MaterialApp(
        home: FlutterMap(
          options: const MapOptions(initialCenter: LatLng(59, 6)),
          children: [LivePacketLayer(routes: routes.stream)],
        ),
      ),
    );
    await tester.pump();
    return tester.state(find.byType(LivePacketLayer));
  }

  testWidgets('a packet flies, fades and leaves the map idle', (tester) async {
    final layer = await pumpLayer(tester);
    expect(tester.binding.hasScheduledFrame, isFalse);

    routes.add(route());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(layer.flights, hasLength(1));
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(seconds: 4));
    await tester.pump();
    expect(layer.flights, isEmpty);
    expect(tester.binding.hasScheduledFrame, isFalse);

    // The clock starts over for the next one.
    routes.add(route());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(layer.flights, hasLength(1));
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('a busy network cannot pile up packets', (tester) async {
    final layer = await pumpLayer(tester);
    for (var i = 0; i < 500; i++) {
      routes.add(route());
    }
    await tester.pump();
    expect(layer.flights.length, maxLiveFlights);
    await tester.pump(const Duration(milliseconds: 10));
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(layer.flights, isEmpty);
  });
}
