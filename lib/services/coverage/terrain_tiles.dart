import 'dart:math' as math;
import 'dart:typed_data';

/// Web Mercator tile math and Terrarium elevation decoding for the antenna
/// coverage tool.
///
/// Terrarium tiles are 256 px PNG tiles in the standard XYZ scheme. Each pixel
/// stores an elevation as `R * 256 + G + B / 256 - 32768` metres.
class TerrainTiles {
  TerrainTiles._();

  static const int tileSize = 256;

  /// WGS84 equatorial radius used by Web Mercator.
  static const double _mercatorRadius = 6378137.0;

  /// Highest latitude Web Mercator can show.
  static const double maxLatitude = 85.05112878;

  /// Zoom level used for a coverage radius, chosen so one layer needs about
  /// five tiles across: 5 km and below → 13, 10 km → 12, 20 km → 11,
  /// 40 km → 10, up to 100 km → 9, larger (150 km) → 8.
  static int zoomForRadius(double radiusMeters) {
    if (radiusMeters <= 5000) return 13;
    if (radiusMeters <= 10000) return 12;
    if (radiusMeters <= 20000) return 11;
    if (radiusMeters <= 40000) return 10;
    if (radiusMeters <= 100000) return 9;
    return 8;
  }

  /// Size of the world in pixels at [zoom].
  static double worldSize(int zoom) => tileSize * math.pow(2, zoom).toDouble();

  /// Global pixel X of [longitude] at [zoom].
  static double lonToPixelX(double longitude, int zoom) {
    return (longitude + 180.0) / 360.0 * worldSize(zoom);
  }

  /// Global pixel Y of [latitude] at [zoom].
  static double latToPixelY(double latitude, int zoom) {
    final lat = latitude.clamp(-maxLatitude, maxLatitude) * math.pi / 180.0;
    final y = math.log(math.tan(lat) + 1.0 / math.cos(lat));
    return (1.0 - y / math.pi) / 2.0 * worldSize(zoom);
  }

  /// Longitude of global pixel X at [zoom].
  static double pixelXToLon(double x, int zoom) {
    return x / worldSize(zoom) * 360.0 - 180.0;
  }

  /// Latitude of global pixel Y at [zoom].
  static double pixelYToLat(double y, int zoom) {
    final n = math.pi * (1.0 - 2.0 * y / worldSize(zoom));
    return math.atan((math.exp(n) - math.exp(-n)) / 2.0) * 180.0 / math.pi;
  }

  /// Ground distance covered by one pixel at [latitude] and [zoom].
  static double metersPerPixel(double latitude, int zoom) {
    final lat = latitude * math.pi / 180.0;
    final circumference = 2.0 * math.pi * _mercatorRadius;
    return circumference * math.cos(lat) / worldSize(zoom);
  }

  /// Decodes Terrarium RGBA pixels into elevations in metres.
  ///
  /// Values below sea level are raised to 0: Terrarium tiles carry seabed
  /// depth, but a radio path over the sea runs over the water surface.
  static Float32List decodeTerrarium(Uint8List rgba) {
    final count = rgba.length ~/ 4;
    final out = Float32List(count);
    for (var i = 0; i < count; i++) {
      final o = i * 4;
      final r = rgba[o];
      final g = rgba[o + 1];
      final b = rgba[o + 2];
      final elevation = r * 256.0 + g + b / 256.0 - 32768.0;
      out[i] = elevation < 0 ? 0 : elevation;
    }
    return out;
  }
}

/// One XYZ tile.
class TileId {
  final int z;
  final int x;
  final int y;

  const TileId(this.z, this.x, this.y);

  @override
  bool operator ==(Object other) =>
      other is TileId && other.z == z && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(z, x, y);

  @override
  String toString() => '$z/$x/$y';
}

/// The block of tiles, and the pixel window inside it, that covers a circle
/// around a point.
class TileWindow {
  final int zoom;

  /// First and last tile column and row, inclusive.
  final int minTileX;
  final int maxTileX;
  final int minTileY;
  final int maxTileY;

  /// Global pixel coordinates of the window's top-left corner and its size.
  final int originX;
  final int originY;
  final int width;
  final int height;

  const TileWindow({
    required this.zoom,
    required this.minTileX,
    required this.maxTileX,
    required this.minTileY,
    required this.maxTileY,
    required this.originX,
    required this.originY,
    required this.width,
    required this.height,
  });

  /// The window around ([latitude], [longitude]) that holds a circle of
  /// [radiusMeters], at the zoom from [TerrainTiles.zoomForRadius].
  factory TileWindow.around({
    required double latitude,
    required double longitude,
    required double radiusMeters,
    int? zoom,
  }) {
    final z = zoom ?? TerrainTiles.zoomForRadius(radiusMeters);
    final cx = TerrainTiles.lonToPixelX(longitude, z);
    final cy = TerrainTiles.latToPixelY(latitude, z);
    final radiusPx = radiusMeters / TerrainTiles.metersPerPixel(latitude, z);
    final worldPx = TerrainTiles.worldSize(z).toInt();

    final left = math.max(0, (cx - radiusPx).floor() - 1);
    final top = math.max(0, (cy - radiusPx).floor() - 1);
    final right = math.min(worldPx - 1, (cx + radiusPx).ceil() + 1);
    final bottom = math.min(worldPx - 1, (cy + radiusPx).ceil() + 1);

    const size = TerrainTiles.tileSize;
    return TileWindow(
      zoom: z,
      minTileX: left ~/ size,
      maxTileX: right ~/ size,
      minTileY: top ~/ size,
      maxTileY: bottom ~/ size,
      originX: left,
      originY: top,
      width: right - left + 1,
      height: bottom - top + 1,
    );
  }

  /// Every tile the window touches, row by row.
  List<TileId> get tiles => [
    for (var y = minTileY; y <= maxTileY; y++)
      for (var x = minTileX; x <= maxTileX; x++) TileId(zoom, x, y),
  ];

  int get tileCount => (maxTileX - minTileX + 1) * (maxTileY - minTileY + 1);
}
