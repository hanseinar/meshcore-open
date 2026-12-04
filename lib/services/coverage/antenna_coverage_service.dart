import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:image/image.dart' as img;
import 'package:latlong2/latlong.dart';

import '../map_tile_cache_repository.dart';
import '../timeout_file_service.dart';
import 'coverage_smoothing.dart';
import 'terrain_tiles.dart';
import 'viewshed.dart';

/// Loads the PNG bytes of one Terrarium tile.
typedef TerrainTileLoader = Future<Uint8List> Function(TileId tile);

/// What to calculate for one coverage layer.
class CoverageRequest {
  final double latitude;
  final double longitude;
  final double radiusMeters;
  final double transmitterHeightMeters;
  final double receiverHeightMeters;

  /// Overlay colour as 0xAARRGGBB, alpha included.
  final int colorArgb;

  final double kFactor;

  const CoverageRequest({
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    required this.transmitterHeightMeters,
    required this.receiverHeightMeters,
    required this.colorArgb,
    this.kFactor = AntennaCoverageService.defaultKFactor,
  });
}

/// A calculated layer, ready for an `OverlayImage`.
class CoverageOverlay {
  final LatLngBounds bounds;

  /// PNG of the overlay: the layer colour where the site is in line of sight,
  /// transparent elsewhere.
  final Uint8List png;

  /// Visible share of the area inside the radius, 0 to 1.
  final double visibleFraction;

  /// Ground elevation at the antenna site in metres.
  final double siteElevationMeters;

  /// Zoom level of the terrain tiles used.
  final int zoom;

  const CoverageOverlay({
    required this.bounds,
    required this.png,
    required this.visibleFraction,
    required this.siteElevationMeters,
    required this.zoom,
  });
}

/// Calculates antenna coverage layers from Terrarium terrain tiles.
///
/// Tiles come from the AWS Open Data terrain tiles (Mapzen/Tilezen), which use
/// Kartverket's 10 m terrain model for Norway at the zoom levels used here.
/// They are cached on the device, so a site can be recalculated offline.
class AntennaCoverageService {
  static const double defaultKFactor = 4.0 / 3.0;
  static const String cacheKey = 'terrain_tile_cache';
  static const String tileUrlTemplate =
      'https://elevation-tiles-prod.s3.amazonaws.com/terrarium/{z}/{x}/{y}.png';

  /// Tiles fetched at the same time.
  static const int _parallelDownloads = 6;

  static CacheManager? _sharedCacheManager;

  final TerrainTileLoader _tileLoader;

  AntennaCoverageService({TerrainTileLoader? tileLoader})
    : _tileLoader = tileLoader ?? _loadCachedTile;

  static String tileUrl(TileId tile) {
    return tileUrlTemplate
        .replaceFirst('{z}', '${tile.z}')
        .replaceFirst('{x}', '${tile.x}')
        .replaceFirst('{y}', '${tile.y}');
  }

  static CacheManager get _cacheManager {
    return _sharedCacheManager ??= CacheManager(
      Config(
        cacheKey,
        stalePeriod: const Duration(days: 365),
        maxNrOfCacheObjects: 5000,
        repo: createMapTileCacheRepository(cacheKey),
        fileService: TimeoutFileService(timeout: const Duration(seconds: 30)),
      ),
    );
  }

  static Future<Uint8List> _loadCachedTile(TileId tile) async {
    final url = tileUrl(tile);
    final file = await _cacheManager.getSingleFile(url, key: url);
    return file.readAsBytes();
  }

  /// Calculates one layer. [onProgress] reports tiles loaded out of total.
  ///
  /// Throws when a tile cannot be loaded or decoded.
  Future<CoverageOverlay> calculate(
    CoverageRequest request, {
    void Function(int loaded, int total)? onProgress,
  }) async {
    final window = TileWindow.around(
      latitude: request.latitude,
      longitude: request.longitude,
      radiusMeters: request.radiusMeters,
    );
    final tiles = window.tiles;
    final pngs = List<Uint8List?>.filled(tiles.length, null);
    var loaded = 0;
    onProgress?.call(0, tiles.length);
    for (var start = 0; start < tiles.length; start += _parallelDownloads) {
      final end = math.min(start + _parallelDownloads, tiles.length);
      await Future.wait([
        for (var i = start; i < end; i++)
          _tileLoader(tiles[i]).then((bytes) {
            pngs[i] = bytes;
            loaded++;
            onProgress?.call(loaded, tiles.length);
          }),
      ]);
    }

    final job = CoveragePngJob(
      window: window,
      tilePngs: [for (final png in pngs) png!],
      request: request,
    );
    final result = await compute(runCoveragePngJob, job);

    final zoom = window.zoom;
    final x0 = window.originX + result.left;
    final y0 = window.originY + result.top;
    final north = TerrainTiles.pixelYToLat(y0.toDouble(), zoom);
    final south = TerrainTiles.pixelYToLat(
      (y0 + result.sourceHeight).toDouble(),
      zoom,
    );
    final west = TerrainTiles.pixelXToLon(x0.toDouble(), zoom);
    final east = TerrainTiles.pixelXToLon(
      (x0 + result.sourceWidth).toDouble(),
      zoom,
    );
    return CoverageOverlay(
      bounds: LatLngBounds(LatLng(south, west), LatLng(north, east)),
      png: result.png,
      visibleFraction: result.visibleFraction,
      siteElevationMeters: result.siteElevationMeters,
      zoom: zoom,
    );
  }
}

/// A [CoverageJob] that starts from tile PNGs and ends in an overlay PNG.
class CoveragePngJob {
  final TileWindow window;
  final List<Uint8List> tilePngs;
  final CoverageRequest request;

  const CoveragePngJob({
    required this.window,
    required this.tilePngs,
    required this.request,
  });
}

/// The overlay of a [CoveragePngJob].
class CoveragePngResult {
  final Uint8List png;
  final double visibleFraction;
  final double siteElevationMeters;

  /// Part of the tile window the PNG covers, in terrain pixels.
  final int left;
  final int top;
  final int sourceWidth;
  final int sourceHeight;

  const CoveragePngResult({
    required this.png,
    required this.visibleFraction,
    required this.siteElevationMeters,
    required this.left,
    required this.top,
    required this.sourceWidth,
    required this.sourceHeight,
  });
}

/// Decodes a Terrarium PNG tile into 256×256 RGBA pixels.
///
/// Uses a pure-Dart decoder, so no platform colour management can change the
/// encoded heights.
Uint8List decodeTerrainTilePng(Uint8List png) {
  const size = TerrainTiles.tileSize;
  final image = img.decodePng(png);
  if (image == null || image.width != size || image.height != size) {
    throw const FormatException('Not a 256×256 terrain tile');
  }
  final out = Uint8List(size * size * 4);
  var o = 0;
  for (final pixel in image) {
    out[o] = pixel.r.toInt();
    out[o + 1] = pixel.g.toInt();
    out[o + 2] = pixel.b.toInt();
    out[o + 3] = 255;
    o += 4;
  }
  return out;
}

/// Runs a [CoveragePngJob]. Top level so `compute` can send it to an isolate.
CoveragePngResult runCoveragePngJob(CoveragePngJob job) {
  final request = job.request;
  final raster = runCoverageJob(
    CoverageJob(
      window: job.window,
      tilePixels: [for (final png in job.tilePngs) decodeTerrainTilePng(png)],
      latitude: request.latitude,
      longitude: request.longitude,
      radiusMeters: request.radiusMeters,
      transmitterHeightMeters: request.transmitterHeightMeters,
      receiverHeightMeters: request.receiverHeightMeters,
      kFactor: request.kFactor,
      colorArgb: request.colorArgb,
    ),
  );
  final smooth = CoverageSmoothing.smooth(
    raster.rgba,
    raster.width,
    raster.height,
  );
  final overlay = img.Image.fromBytes(
    width: smooth?.width ?? raster.width,
    height: smooth?.height ?? raster.height,
    bytes: (smooth?.rgba ?? raster.rgba).buffer,
    numChannels: 4,
  );
  return CoveragePngResult(
    png: img.encodePng(overlay, level: 1),
    visibleFraction: raster.visibleFraction,
    siteElevationMeters: raster.siteElevationMeters,
    left: smooth?.left ?? 0,
    top: smooth?.top ?? 0,
    sourceWidth: smooth?.sourceWidth ?? raster.width,
    sourceHeight: smooth?.sourceHeight ?? raster.height,
  );
}
