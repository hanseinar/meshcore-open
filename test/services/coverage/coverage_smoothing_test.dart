import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/services/coverage/coverage_smoothing.dart';

const _pixel = [37, 99, 235, 128];

Uint8List _raster(int w, int h, bool Function(int x, int y) on) {
  final rgba = Uint8List(w * h * 4);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      if (on(x, y)) rgba.setAll((y * w + x) * 4, _pixel);
    }
  }
  return rgba;
}

int _alphaAt(SmoothedCoverage s, int x, int y) =>
    s.rgba[(y * s.width + x) * 4 + 3];

void main() {
  test('an empty raster gives no image', () {
    expect(
      CoverageSmoothing.smooth(_raster(10, 10, (_, _) => false), 10, 10),
      isNull,
    );
  });

  test('crops to the coloured area with one pixel of margin', () {
    final s = CoverageSmoothing.smooth(
      _raster(100, 80, (x, y) => x >= 40 && x < 50 && y >= 30 && y < 40),
      100,
      80,
      maxSide: 48,
    )!;
    expect(s.left, 39);
    expect(s.top, 29);
    expect(s.sourceWidth, 12);
    expect(s.sourceHeight, 12);
    expect(s.width, 48);
    expect(s.height, 48);
  });

  test('inside keeps the full colour and outside stays clear', () {
    final s = CoverageSmoothing.smooth(
      _raster(40, 40, (x, y) => x >= 10 && x < 30 && y >= 10 && y < 30),
      40,
      40,
      maxSide: 88,
    )!;
    expect(s.width, 88);
    final c = s.width ~/ 2;
    final o = (c * s.width + c) * 4;
    expect(s.rgba.sublist(o, o + 4), _pixel);
    expect(_alphaAt(s, 0, 0), 0);
    expect(_alphaAt(s, s.width - 1, s.height - 1), 0);
  });

  test('staircase edges get intermediate alpha', () {
    final s = CoverageSmoothing.smooth(
      _raster(20, 20, (x, y) => x > y),
      20,
      20,
      maxSide: 84,
    )!;
    var partial = 0;
    for (var i = 3; i < s.rgba.length; i += 4) {
      if (s.rgba[i] > 0 && s.rgba[i] < 128) partial++;
    }
    expect(partial, greaterThan(0));
  });

  test('a single visible sample is not removed', () {
    final rgba = _raster(9, 9, (x, y) => x == 4 && y == 4);
    for (final max in [3, 6, 12]) {
      final s = CoverageSmoothing.smooth(rgba, 9, 9, maxSide: max)!;
      var best = 0;
      for (var i = 3; i < s.rgba.length; i += 4) {
        if (s.rgba[i] > best) best = s.rgba[i];
      }
      expect(best, greaterThanOrEqualTo(64), reason: 'max side $max');
    }
  });

  test('factor keeps the image bounded', () {
    expect(CoverageSmoothing.factorFor(1020, 1020), 2);
    expect(CoverageSmoothing.factorFor(1273, 1273), 2);
    expect(CoverageSmoothing.factorFor(400, 300), 4);
    expect(CoverageSmoothing.factorFor(3000, 10), 1);
  });

  test('coverage ramp is monotonic and centred on 0.5', () {
    expect(CoverageSmoothing.coverage(0.35), 0);
    expect(CoverageSmoothing.coverage(0.65), 1);
    expect(CoverageSmoothing.coverage(0.5), closeTo(0.5, 1e-9));
    var prev = 0.0;
    for (var v = 0.0; v <= 1.0; v += 0.01) {
      final k = CoverageSmoothing.coverage(v);
      expect(k, greaterThanOrEqualTo(prev));
      prev = k;
    }
  });
}
