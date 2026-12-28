import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:meshcore_open/services/network_map/network_map_api_client.dart';
import 'package:meshcore_open/widgets/network_map_online_layer.dart';

const _center = LatLng(59.2, 6.2);

NetworkMapRepeater _repeater(String key, LatLng point) => NetworkMapRepeater(
  key: key,
  name: key,
  type: 2,
  cell: NetworkMapCell(cell: key, center: point, boundary: const []),
  locationSource: 'advert',
  confidence: 1,
  status: NetworkMapRepeaterStatus.active,
  confirmed: true,
  sightings: 1,
  firstSeen: null,
  lastSeen: null,
);

void main() {
  testWidgets('a small dot in a dense view opens the node nearest the finger', (
    tester,
  ) async {
    final controller = NetworkMapOnlineController();
    addTearDown(controller.dispose);
    // At zoom 10 one degree of longitude is 256 * 1024 / 360 px.
    const pixel = 360 / (256 * 1024);
    final opened = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: FlutterMap(
          options: const MapOptions(initialCenter: _center, initialZoom: 10),
          children: buildNetworkMapOnlineLayers(
            controller: controller,
            repeaters: [
              for (var i = 0; i < networkMapMarkerWidgetLimit; i++)
                _repeater('far$i', LatLng(40, 20 + i * 0.01)),
              _repeater('a', _center),
              _repeater('b', const LatLng(59.2, 6.2 + 20 * pixel)),
            ],
            localMarkerKeys: const {},
            onTap: (repeater) => opened.add(repeater.key),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(InternetNodeRing), findsNothing);

    final middle = tester.getCenter(find.byType(FlutterMap));
    for (final dx in [-12.0, 8.0, 12.0, 60.0]) {
      await tester.tapAt(middle + Offset(dx, 0));
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(opened, ['a', 'a', 'b']);
  });
}
