import 'dart:math' as math;
import 'dart:typed_data';

/// A smoothed coverage image and where it sits in the source raster.
class SmoothedCoverage {
  /// Size of the smoothed image in pixels.
  final int width;
  final int height;

  /// RGBA pixels of the smoothed image.
  final Uint8List rgba;

  /// Crop of the source raster the image covers, in source pixels.
  final int left;
  final int top;
  final int sourceWidth;
  final int sourceHeight;

  const SmoothedCoverage({
    required this.width,
    required this.height,
    required this.rgba,
    required this.left,
    required this.top,
    required this.sourceWidth,
    required this.sourceHeight,
  });
}

/// Turns the blocky one-pixel-per-terrain-sample coverage raster into a
/// smoother overlay.
///
/// Crops to the coloured area, upsamples the visibility mask bilinearly and
/// draws the edge along the half-way contour with a short alpha ramp. Visible
/// samples are never removed: each one stays coloured around its own centre.
class CoverageSmoothing {
  CoverageSmoothing._();

  /// Largest side of the smoothed image in pixels, to bound memory per layer.
  static const int defaultMaxSide = 2600;

  /// Upsampling factor for a cropped raster of the given size.
  static int factorFor(int width, int height, {int maxSide = defaultMaxSide}) {
    final side = math.max(width, height);
    if (side <= 0) return 1;
    return (maxSide ~/ side).clamp(1, 4);
  }

  /// Alpha weight for an interpolated mask value: a smooth step centred on 0.5.
  static double coverage(double v) {
    const lo = 0.35, hi = 0.65;
    if (v <= lo) return 0;
    if (v >= hi) return 1;
    final t = (v - lo) / (hi - lo);
    return t * t * (3 - 2 * t);
  }

  /// Smooths an RGBA raster of one colour. Returns null when nothing is
  /// coloured.
  static SmoothedCoverage? smooth(
    Uint8List rgba,
    int width,
    int height, {
    int maxSide = defaultMaxSide,
  }) {
    var minX = width, minY = height, maxX = -1, maxY = -1;
    var cr = 0, cg = 0, cb = 0, ca = 0;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final o = (y * width + x) * 4;
        if (rgba[o + 3] == 0) continue;
        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
        if (y < minY) minY = y;
        if (y > maxY) maxY = y;
        if (ca == 0) {
          cr = rgba[o];
          cg = rgba[o + 1];
          cb = rgba[o + 2];
          ca = rgba[o + 3];
        }
      }
    }
    if (maxX < 0) return null;
    minX = math.max(0, minX - 1);
    minY = math.max(0, minY - 1);
    maxX = math.min(width - 1, maxX + 1);
    maxY = math.min(height - 1, maxY + 1);
    final cw = maxX - minX + 1;
    final ch = maxY - minY + 1;

    final mask = Float32List(cw * ch);
    for (var y = 0; y < ch; y++) {
      for (var x = 0; x < cw; x++) {
        if (rgba[((y + minY) * width + x + minX) * 4 + 3] != 0) {
          mask[y * cw + x] = 1;
        }
      }
    }

    final f = factorFor(cw, ch, maxSide: maxSide);
    final ow = cw * f;
    final oh = ch * f;
    final out = Uint8List(ow * oh * 4);
    for (var oy = 0; oy < oh; oy++) {
      // Sample position in mask pixel units, centres at .5.
      final sy = (oy + 0.5) / f - 0.5;
      final y0 = sy.floor();
      final fy = sy - y0;
      final ya = y0.clamp(0, ch - 1);
      final yb = (y0 + 1).clamp(0, ch - 1);
      for (var ox = 0; ox < ow; ox++) {
        final sx = (ox + 0.5) / f - 0.5;
        final x0 = sx.floor();
        final fx = sx - x0;
        final xa = x0.clamp(0, cw - 1);
        final xb = (x0 + 1).clamp(0, cw - 1);
        final top = mask[ya * cw + xa] * (1 - fx) + mask[ya * cw + xb] * fx;
        final bottom = mask[yb * cw + xa] * (1 - fx) + mask[yb * cw + xb] * fx;
        final k = coverage(top * (1 - fy) + bottom * fy);
        if (k <= 0) continue;
        // Straight (not premultiplied) RGBA: only alpha follows the edge.
        final o = (oy * ow + ox) * 4;
        out[o] = cr;
        out[o + 1] = cg;
        out[o + 2] = cb;
        out[o + 3] = (ca * k + 0.5).floor();
      }
    }

    return SmoothedCoverage(
      width: ow,
      height: oh,
      rgba: out,
      left: minX,
      top: minY,
      sourceWidth: cw,
      sourceHeight: ch,
    );
  }
}
