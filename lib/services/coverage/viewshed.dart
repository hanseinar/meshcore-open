import 'dart:math' as math;
import 'dart:typed_data';

import 'terrain_tiles.dart';

/// Elevations in metres on a grid of Web Mercator pixels, row by row.
class ElevationGrid {
  final int width;
  final int height;
  final Float32List data;

  ElevationGrid(this.width, this.height, this.data)
    : assert(data.length == width * height);

  double at(int x, int y) => data[y * width + x];
}

/// Everything a viewshed needs, as plain data so it can run in an isolate.
class ViewshedInput {
  final ElevationGrid grid;

  /// Observer position in grid pixels.
  final double observerX;
  final double observerY;

  final double radiusPixels;

  /// Ground distance of one pixel near the observer.
  final double metersPerPixel;

  /// Antenna heights above ground at the observer and at each target.
  final double transmitterHeightMeters;
  final double receiverHeightMeters;

  /// Effective earth radius factor for refraction (4/3 is standard).
  final double kFactor;

  const ViewshedInput({
    required this.grid,
    required this.observerX,
    required this.observerY,
    required this.radiusPixels,
    required this.metersPerPixel,
    required this.transmitterHeightMeters,
    required this.receiverHeightMeters,
    required this.kFactor,
  });
}

/// Line-of-sight viewshed over a terrain grid.
///
/// Casts one ray from the observer to every pixel on the square around the
/// radius and walks it one pixel at a time. A pixel is visible when the line
/// from the observer antenna to an antenna [ViewshedInput.receiverHeightMeters]
/// above that pixel clears all terrain nearer the observer on the ray. Earth
/// curvature is applied with the effective radius `kFactor * 6371 km`.
///
/// Returns one byte per grid pixel: 1 visible, 0 hidden or outside the radius.
Uint8List computeViewshed(ViewshedInput input) {
  final grid = input.grid;
  final mask = Uint8List(grid.width * grid.height);
  final ox = input.observerX;
  final oy = input.observerY;
  final oxi = ox.round();
  final oyi = oy.round();
  if (oxi < 0 || oyi < 0 || oxi >= grid.width || oyi >= grid.height) {
    return mask;
  }

  final observerHeight = grid.at(oxi, oyi) + input.transmitterHeightMeters;
  final effectiveRadius = input.kFactor * 6371000.0;
  final radius = input.radiusPixels;
  final reach = radius.ceil();
  mask[oyi * grid.width + oxi] = 1;

  void castRay(int targetX, int targetY) {
    final dx = targetX - oxi;
    final dy = targetY - oyi;
    final steps = math.max(dx.abs(), dy.abs());
    if (steps == 0) return;
    var maxSlope = double.negativeInfinity;
    for (var i = 1; i <= steps; i++) {
      final x = oxi + dx * i / steps;
      final y = oyi + dy * i / steps;
      final distancePx = math.sqrt((x - ox) * (x - ox) + (y - oy) * (y - oy));
      if (distancePx > radius) break;
      final cx = x.round();
      final cy = y.round();
      if (cx < 0 || cy < 0 || cx >= grid.width || cy >= grid.height) break;
      if (distancePx < 0.5) continue;

      final distance = distancePx * input.metersPerPixel;
      final drop = distance * distance / (2.0 * effectiveRadius);
      final ground = grid.at(cx, cy) - drop;
      final targetSlope =
          (ground + input.receiverHeightMeters - observerHeight) / distance;
      if (targetSlope >= maxSlope) {
        mask[cy * grid.width + cx] = 1;
      }
      final terrainSlope = (ground - observerHeight) / distance;
      if (terrainSlope > maxSlope) maxSlope = terrainSlope;
    }
  }

  for (var i = -reach; i <= reach; i++) {
    castRay(oxi + i, oyi - reach);
    castRay(oxi + i, oyi + reach);
    castRay(oxi - reach, oyi + i);
    castRay(oxi + reach, oyi + i);
  }
  return mask;
}

/// A coverage calculation for one layer, from decoded tile pixels to an
/// overlay image, as plain data so it can run in an isolate.
class CoverageJob {
  final TileWindow window;

  /// RGBA pixels of each tile in [TileWindow.tiles] order, 256×256 each.
  final List<Uint8List> tilePixels;

  final double latitude;
  final double longitude;
  final double radiusMeters;
  final double transmitterHeightMeters;
  final double receiverHeightMeters;
  final double kFactor;

  /// Overlay colour as 0xAARRGGBB, alpha included.
  final int colorArgb;

  const CoverageJob({
    required this.window,
    required this.tilePixels,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    required this.transmitterHeightMeters,
    required this.receiverHeightMeters,
    required this.kFactor,
    required this.colorArgb,
  });
}

/// The result of a [CoverageJob].
class CoverageRaster {
  final int width;
  final int height;

  /// RGBA overlay pixels: [CoverageJob.colorArgb] where visible, transparent
  /// elsewhere.
  final Uint8List rgba;

  /// Visible share of the pixels inside the radius, 0 to 1.
  final double visibleFraction;

  /// Ground elevation at the antenna site in metres.
  final double siteElevationMeters;

  const CoverageRaster({
    required this.width,
    required this.height,
    required this.rgba,
    required this.visibleFraction,
    required this.siteElevationMeters,
  });
}

/// Builds the window's elevation grid from its tiles.
ElevationGrid buildWindowGrid(TileWindow window, List<Uint8List> tilePixels) {
  const size = TerrainTiles.tileSize;
  final tiles = window.tiles;
  if (tilePixels.length != tiles.length) {
    throw ArgumentError('Expected ${tiles.length} tiles');
  }
  final data = Float32List(window.width * window.height);
  for (var t = 0; t < tiles.length; t++) {
    final pixels = tilePixels[t];
    if (pixels.length != size * size * 4) {
      throw ArgumentError('Tile ${tiles[t]} is not 256×256 RGBA');
    }
    final elevations = TerrainTiles.decodeTerrarium(pixels);
    final tileLeft = tiles[t].x * size - window.originX;
    final tileTop = tiles[t].y * size - window.originY;
    final x0 = math.max(0, tileLeft);
    final y0 = math.max(0, tileTop);
    final x1 = math.min(window.width, tileLeft + size);
    final y1 = math.min(window.height, tileTop + size);
    for (var y = y0; y < y1; y++) {
      final srcRow = (y - tileTop) * size;
      final dstRow = y * window.width;
      for (var x = x0; x < x1; x++) {
        data[dstRow + x] = elevations[srcRow + x - tileLeft];
      }
    }
  }
  return ElevationGrid(window.width, window.height, data);
}

/// Runs a [CoverageJob]. Top level so `compute` can send it to an isolate.
CoverageRaster runCoverageJob(CoverageJob job) {
  final window = job.window;
  final zoom = window.zoom;
  final grid = buildWindowGrid(window, job.tilePixels);
  final observerX = TerrainTiles.lonToPixelX(job.longitude, zoom);
  final observerY = TerrainTiles.latToPixelY(job.latitude, zoom);
  final metersPerPixel = TerrainTiles.metersPerPixel(job.latitude, zoom);
  final input = ViewshedInput(
    grid: grid,
    observerX: observerX - window.originX,
    observerY: observerY - window.originY,
    radiusPixels: job.radiusMeters / metersPerPixel,
    metersPerPixel: metersPerPixel,
    transmitterHeightMeters: job.transmitterHeightMeters,
    receiverHeightMeters: job.receiverHeightMeters,
    kFactor: job.kFactor,
  );
  final mask = computeViewshed(input);

  final a = (job.colorArgb >> 24) & 0xFF;
  final r = (job.colorArgb >> 16) & 0xFF;
  final g = (job.colorArgb >> 8) & 0xFF;
  final b = job.colorArgb & 0xFF;
  final rgba = Uint8List(mask.length * 4);
  var visible = 0;
  var inside = 0;
  final radiusSquared = input.radiusPixels * input.radiusPixels;
  for (var y = 0; y < grid.height; y++) {
    final ddy = y - input.observerY;
    for (var x = 0; x < grid.width; x++) {
      final ddx = x - input.observerX;
      if (ddx * ddx + ddy * ddy > radiusSquared) continue;
      inside++;
      final i = y * grid.width + x;
      if (mask[i] == 0) continue;
      visible++;
      final o = i * 4;
      rgba[o] = r;
      rgba[o + 1] = g;
      rgba[o + 2] = b;
      rgba[o + 3] = a;
    }
  }

  final siteX = input.observerX.round().clamp(0, grid.width - 1);
  final siteY = input.observerY.round().clamp(0, grid.height - 1);
  return CoverageRaster(
    width: grid.width,
    height: grid.height,
    rgba: rgba,
    visibleFraction: inside == 0 ? 0 : visible / inside,
    siteElevationMeters: grid.at(siteX, siteY),
  );
}
