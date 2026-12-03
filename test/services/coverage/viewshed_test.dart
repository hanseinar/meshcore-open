import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/services/coverage/terrain_tiles.dart';
import 'package:meshcore_open/services/coverage/viewshed.dart';

ElevationGrid _flat(int size, double height) {
  return ElevationGrid(
    size,
    size,
    Float32List(size * size)..fillRange(0, size * size, height),
  );
}

ViewshedInput _input(
  ElevationGrid grid, {
  double radius = 100,
  double metersPerPixel = 10,
  double tx = 10,
  double rx = 2,
}) {
  return ViewshedInput(
    grid: grid,
    observerX: grid.width ~/ 2 + 0.0,
    observerY: grid.height ~/ 2 + 0.0,
    radiusPixels: radius,
    metersPerPixel: metersPerPixel,
    transmitterHeightMeters: tx,
    receiverHeightMeters: rx,
    kFactor: 4 / 3,
  );
}

bool _visible(Uint8List mask, ElevationGrid grid, int x, int y) {
  return mask[y * grid.width + x] == 1;
}

/// A 256×256 Terrarium tile with every pixel at [height] metres.
Uint8List _terrariumTile(int height) {
  final value = height + 32768;
  final pixels = Uint8List(256 * 256 * 4);
  for (var i = 0; i < 256 * 256; i++) {
    pixels[i * 4] = value >> 8;
    pixels[i * 4 + 1] = value & 0xFF;
    pixels[i * 4 + 3] = 255;
  }
  return pixels;
}

void main() {
  group('computeViewshed', () {
    test('everything within the radius is visible on flat ground', () {
      final grid = _flat(201, 50);
      final mask = computeViewshed(_input(grid));
      for (var y = 0; y < grid.height; y++) {
        for (var x = 0; x < grid.width; x++) {
          final dx = x - 100;
          final dy = y - 100;
          final distance = math.sqrt(dx * dx + dy * dy);
          if (distance <= 99) {
            expect(_visible(mask, grid, x, y), isTrue, reason: '$x,$y');
          }
          if (distance > 101) {
            expect(_visible(mask, grid, x, y), isFalse, reason: '$x,$y');
          }
        }
      }
    });

    test('a ridge hides the ground behind it', () {
      final grid = _flat(201, 0);
      for (var y = 0; y < grid.height; y++) {
        grid.data[y * grid.width + 120] = 200;
      }
      final mask = computeViewshed(_input(grid));
      expect(_visible(mask, grid, 110, 100), isTrue);
      expect(_visible(mask, grid, 120, 100), isTrue);
      expect(_visible(mask, grid, 130, 100), isFalse);
      expect(_visible(mask, grid, 190, 100), isFalse);
      expect(_visible(mask, grid, 10, 100), isTrue);
    });

    test('a high site sees over a low ridge', () {
      final grid = _flat(201, 0);
      for (var y = 0; y < grid.height; y++) {
        grid.data[y * grid.width + 120] = 5;
      }
      grid.data[100 * grid.width + 100] = 500;
      final mask = computeViewshed(_input(grid));
      expect(_visible(mask, grid, 190, 100), isTrue);
    });

    test('earth curvature limits the range over flat ground', () {
      // 300 px at 100 m per pixel: 30 km. With 1 m antennas the radio
      // horizon is about 8 km.
      final grid = _flat(601, 0);
      final mask = computeViewshed(
        _input(grid, radius: 300, metersPerPixel: 100, tx: 1, rx: 1),
      );
      expect(_visible(mask, grid, 330, 300), isTrue);
      expect(_visible(mask, grid, 500, 300), isFalse);
    });

    test('an observer outside the grid sees nothing', () {
      final grid = _flat(11, 0);
      final mask = computeViewshed(
        ViewshedInput(
          grid: grid,
          observerX: -5,
          observerY: 5,
          radiusPixels: 5,
          metersPerPixel: 10,
          transmitterHeightMeters: 10,
          receiverHeightMeters: 2,
          kFactor: 4 / 3,
        ),
      );
      expect(mask.every((v) => v == 0), isTrue);
    });
  });

  group('buildWindowGrid', () {
    test('places each tile at its position in the window', () {
      const window = TileWindow(
        zoom: 12,
        minTileX: 10,
        maxTileX: 11,
        minTileY: 20,
        maxTileY: 20,
        originX: 10 * 256 + 200,
        originY: 20 * 256 + 10,
        width: 100,
        height: 50,
      );
      final grid = buildWindowGrid(window, [
        _terrariumTile(100),
        _terrariumTile(300),
      ]);
      expect(grid.width, 100);
      expect(grid.height, 50);
      expect(grid.at(0, 0), 100);
      expect(grid.at(55, 49), 100);
      expect(grid.at(56, 0), 300);
      expect(grid.at(99, 49), 300);
    });

    test('rejects a missing tile', () {
      const window = TileWindow(
        zoom: 12,
        minTileX: 0,
        maxTileX: 1,
        minTileY: 0,
        maxTileY: 0,
        originX: 0,
        originY: 0,
        width: 300,
        height: 10,
      );
      expect(
        () => buildWindowGrid(window, [_terrariumTile(0)]),
        throwsArgumentError,
      );
    });
  });

  test('runCoverageJob colours visible ground inside the radius', () {
    final window = TileWindow.around(
      latitude: 59.2,
      longitude: 6.05,
      radiusMeters: 5000,
    );
    final job = CoverageJob(
      window: window,
      tilePixels: [for (final _ in window.tiles) _terrariumTile(20)],
      latitude: 59.2,
      longitude: 6.05,
      radiusMeters: 5000,
      transmitterHeightMeters: 10,
      receiverHeightMeters: 2,
      kFactor: 4 / 3,
      colorArgb: 0x802563EB,
    );
    final raster = runCoverageJob(job);
    expect(raster.width, window.width);
    expect(raster.height, window.height);
    expect(raster.rgba, hasLength(window.width * window.height * 4));
    expect(raster.visibleFraction, greaterThan(0.99));
    expect(raster.siteElevationMeters, 20);

    final x = raster.width ~/ 2;
    final y = raster.height ~/ 2;
    final o = (y * raster.width + x) * 4;
    expect(raster.rgba.sublist(o, o + 4), [0x25, 0x63, 0xEB, 0x80]);
    expect(raster.rgba.sublist(0, 4), [0, 0, 0, 0]);
  });
}
