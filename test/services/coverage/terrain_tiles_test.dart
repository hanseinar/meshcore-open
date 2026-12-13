import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/services/coverage/terrain_tiles.dart';

void main() {
  group('decodeTerrarium', () {
    test('decodes heights in metres', () {
      final rgba = Uint8List.fromList([
        128, 0, 0, 255, // 0 m
        129, 0, 0, 255, // 256 m
        128, 100, 128, 255, // 100.5 m
        131, 232, 0, 255, // 1000 m
      ]);
      final heights = TerrainTiles.decodeTerrarium(rgba);
      expect(heights, [0, 256, 100.5, 1000]);
    });

    test('raises seabed depth to sea level', () {
      final rgba = Uint8List.fromList([127, 0, 0, 255]);
      expect(TerrainTiles.decodeTerrarium(rgba), [0]);
    });
  });

  group('Web Mercator', () {
    test('origin is the middle of the world at zoom 0', () {
      expect(TerrainTiles.lonToPixelX(0, 0), closeTo(128, 1e-9));
      expect(TerrainTiles.latToPixelY(0, 0), closeTo(128, 1e-9));
    });

    test('pixel and coordinate conversions round-trip', () {
      const lat = 59.2;
      const lon = 6.05;
      final x = TerrainTiles.lonToPixelX(lon, 12);
      final y = TerrainTiles.latToPixelY(lat, 12);
      expect(TerrainTiles.pixelXToLon(x, 12), closeTo(lon, 1e-9));
      expect(TerrainTiles.pixelYToLat(y, 12), closeTo(lat, 1e-9));
    });

    test('metres per pixel follow the standard table', () {
      expect(TerrainTiles.metersPerPixel(0, 0), closeTo(156543.03, 0.01));
      expect(TerrainTiles.metersPerPixel(60, 11), closeTo(38.2, 0.05));
    });
  });

  test('zoom follows the radius', () {
    expect(TerrainTiles.zoomForRadius(5000), 13);
    expect(TerrainTiles.zoomForRadius(10000), 12);
    expect(TerrainTiles.zoomForRadius(20000), 11);
    expect(TerrainTiles.zoomForRadius(40000), 10);
    expect(TerrainTiles.zoomForRadius(70000), 9);
    expect(TerrainTiles.zoomForRadius(100000), 9);
    expect(TerrainTiles.zoomForRadius(150000), 8);
  });

  group('TileWindow', () {
    for (final radius in [
      5000.0,
      10000.0,
      20000.0,
      40000.0,
      70000.0,
      100000.0,
      150000.0,
    ]) {
      test('a ${radius ~/ 1000} km window needs at most 36 tiles', () {
        final window = TileWindow.around(
          latitude: 59.2,
          longitude: 6.05,
          radiusMeters: radius,
        );
        expect(window.tileCount, lessThanOrEqualTo(36));
        expect(window.tiles, hasLength(window.tileCount));
      });
    }

    test('the window holds the whole circle', () {
      const lat = 59.2;
      const lon = 6.05;
      const radius = 20000.0;
      final window = TileWindow.around(
        latitude: lat,
        longitude: lon,
        radiusMeters: radius,
      );
      final z = window.zoom;
      final cx = TerrainTiles.lonToPixelX(lon, z) - window.originX;
      final cy = TerrainTiles.latToPixelY(lat, z) - window.originY;
      final radiusPx = radius / TerrainTiles.metersPerPixel(lat, z);
      expect(cx - radiusPx, greaterThanOrEqualTo(0));
      expect(cy - radiusPx, greaterThanOrEqualTo(0));
      expect(cx + radiusPx, lessThan(window.width));
      expect(cy + radiusPx, lessThan(window.height));
    });

    test('the window lies inside its tiles', () {
      final window = TileWindow.around(
        latitude: 59.2,
        longitude: 6.05,
        radiusMeters: 10000,
      );
      const size = TerrainTiles.tileSize;
      expect(window.originX, greaterThanOrEqualTo(window.minTileX * size));
      expect(window.originY, greaterThanOrEqualTo(window.minTileY * size));
      final right = window.originX + window.width;
      final bottom = window.originY + window.height;
      expect(right, lessThanOrEqualTo((window.maxTileX + 1) * size));
      expect(bottom, lessThanOrEqualTo((window.maxTileY + 1) * size));
    });
  });
}
