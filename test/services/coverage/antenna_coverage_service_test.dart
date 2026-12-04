import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:latlong2/latlong.dart';
import 'package:meshcore_open/services/coverage/antenna_coverage_service.dart';
import 'package:meshcore_open/services/coverage/coverage_smoothing.dart';
import 'package:meshcore_open/services/coverage/terrain_tiles.dart';

/// A 256×256 RGB Terrarium PNG with every pixel at [height] metres.
Uint8List _terrariumPng(int height) {
  final value = height + 32768;
  final image = img.Image(width: 256, height: 256);
  image.clear(img.ColorRgb8(value >> 8, value & 0xFF, 0));
  return img.encodePng(image);
}

const _request = CoverageRequest(
  latitude: 59.2,
  longitude: 6.05,
  radiusMeters: 5000,
  transmitterHeightMeters: 10,
  receiverHeightMeters: 2,
  colorArgb: 0x802563EB,
);

void main() {
  test('tile URL uses the public terrain tile bucket', () {
    expect(
      AntennaCoverageService.tileUrl(const TileId(11, 1058, 597)),
      'https://elevation-tiles-prod.s3.amazonaws.com/terrarium/11/1058/597.png',
    );
  });

  group('decodeTerrainTilePng', () {
    test('keeps the encoded heights', () {
      final rgba = decodeTerrainTilePng(_terrariumPng(1234));
      expect(rgba, hasLength(256 * 256 * 4));
      final heights = TerrainTiles.decodeTerrarium(rgba);
      expect(heights.first, 1234);
      expect(heights.last, 1234);
    });

    test('rejects a tile that is not 256×256', () {
      final png = img.encodePng(img.Image(width: 8, height: 8));
      expect(() => decodeTerrainTilePng(png), throwsFormatException);
    });
  });

  test('calculate builds an overlay around the site', () async {
    final tilePng = _terrariumPng(20);
    final requested = <TileId>[];
    final progress = <int>[];
    final service = AntennaCoverageService(
      tileLoader: (tile) async {
        requested.add(tile);
        return tilePng;
      },
    );

    final overlay = await service.calculate(
      _request,
      onProgress: (loaded, total) => progress.add(loaded),
    );

    final window = TileWindow.around(
      latitude: _request.latitude,
      longitude: _request.longitude,
      radiusMeters: _request.radiusMeters,
    );
    expect(requested.toSet(), window.tiles.toSet());
    expect(progress.first, 0);
    expect(progress.last, window.tileCount);
    expect(overlay.zoom, 13);
    expect(overlay.bounds.contains(const LatLng(59.2, 6.05)), isTrue);
    expect(overlay.bounds.contains(const LatLng(59.3, 6.05)), isFalse);
    expect(overlay.visibleFraction, greaterThan(0.99));
    expect(overlay.siteElevationMeters, 20);

    // The overlay is cropped to the coloured circle and upsampled.
    final metersPerPixel = TerrainTiles.metersPerPixel(59.2, window.zoom);
    final diameter = 2 * _request.radiusMeters / metersPerPixel;
    final decoded = img.decodePng(overlay.png)!;
    expect(decoded.width, greaterThan(diameter * 2 - 4));
    expect(decoded.width, lessThanOrEqualTo(CoverageSmoothing.defaultMaxSide));
    expect(decoded.height, decoded.width);
    final windowWest = TerrainTiles.pixelXToLon(
      window.originX.toDouble(),
      window.zoom,
    );
    final windowNorth = TerrainTiles.pixelYToLat(
      window.originY.toDouble(),
      window.zoom,
    );
    expect(overlay.bounds.west, greaterThan(windowWest));
    expect(overlay.bounds.north, lessThan(windowNorth));
    final centre = decoded.getPixel(decoded.width ~/ 2, decoded.height ~/ 2);
    expect(centre.a, 0x80);
    expect(decoded.getPixel(0, 0).a, 0);
  });

  test('calculate fails when a tile cannot be loaded', () async {
    final service = AntennaCoverageService(
      tileLoader: (tile) async => throw Exception('offline'),
    );
    await expectLater(service.calculate(_request), throwsException);
  });
}
