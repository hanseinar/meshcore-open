import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_map/flutter_map.dart';

import '../services/live_packets/live_route.dart';
import '../theme/mesh_theme.dart';

/// Packets drawn at once. Beyond this the oldest one goes, so a busy network
/// cannot pile up work for the phone.
const int maxLiveFlights = 40;

const Duration _hopTime = Duration(milliseconds: 500);
const Duration _longestTravel = Duration(seconds: 4);
const Duration _fadeTime = Duration(milliseconds: 1500);
const Duration _frameGap = Duration(milliseconds: 33);

class LiveFlight {
  final LiveRoute route;
  final Duration start;

  const LiveFlight(this.route, this.start);

  int get hops => max(1, route.stops.length - 1);

  Duration get hopTime {
    final even = _longestTravel ~/ hops;
    return even < _hopTime ? even : _hopTime;
  }

  Duration get end => start + hopTime * hops + _fadeTime;
}

/// Draws packets flying from node to node. One painter for all of them, about
/// 30 frames a second, and no frames at all while nothing is in the air.
class LivePacketLayer extends StatefulWidget {
  final Stream<LiveRoute> routes;

  const LivePacketLayer({super.key, required this.routes});

  @override
  State<LivePacketLayer> createState() => LivePacketLayerState();
}

class LivePacketLayerState extends State<LivePacketLayer>
    with SingleTickerProviderStateMixin {
  final List<LiveFlight> _flights = [];
  final ValueNotifier<Duration> _now = ValueNotifier(Duration.zero);
  late final Ticker _ticker = createTicker(_onTick);
  StreamSubscription<LiveRoute>? _subscription;

  @visibleForTesting
  List<LiveFlight> get flights => List.unmodifiable(_flights);

  @override
  void initState() {
    super.initState();
    _subscription = widget.routes.listen(_add);
  }

  @override
  void didUpdateWidget(LivePacketLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.routes == widget.routes) return;
    unawaited(_subscription?.cancel());
    _subscription = widget.routes.listen(_add);
  }

  void _add(LiveRoute route) {
    if (!_ticker.isActive) {
      _now.value = Duration.zero;
      unawaited(_ticker.start());
    }
    if (_flights.length >= maxLiveFlights) _flights.removeAt(0);
    _flights.add(LiveFlight(route, _now.value));
  }

  void _onTick(Duration elapsed) {
    if (elapsed - _now.value < _frameGap) return;
    _flights.removeWhere((flight) => flight.end <= elapsed);
    _now.value = elapsed;
    if (_flights.isEmpty) _ticker.stop();
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    _ticker.dispose();
    _now.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    return IgnorePointer(
      child: MobileLayerTransformer(
        child: RepaintBoundary(
          child: CustomPaint(
            size: camera.size,
            painter: _LivePacketPainter(
              flights: _flights,
              now: _now,
              camera: camera,
              still: MediaQuery.disableAnimationsOf(context),
            ),
          ),
        ),
      ),
    );
  }
}

class _LivePacketPainter extends CustomPainter {
  final List<LiveFlight> flights;
  final ValueNotifier<Duration> now;
  final MapCamera camera;

  /// The user turned animations off: show the way at once and fade it.
  final bool still;

  _LivePacketPainter({
    required this.flights,
    required this.now,
    required this.camera,
    required this.still,
  }) : super(repaint: now);

  @override
  void paint(Canvas canvas, Size size) {
    for (final flight in flights) {
      _paintFlight(canvas, flight);
    }
  }

  void _paintFlight(Canvas canvas, LiveFlight flight) {
    final stops = [
      for (final stop in flight.route.stops)
        stop == null ? null : camera.getOffsetFromOrigin(stop),
    ];
    final age = (now.value - flight.start).inMicroseconds;
    final travel = (flight.hopTime * flight.hops).inMicroseconds;
    final fade = ((age - travel) / _fadeTime.inMicroseconds).clamp(0.0, 1.0);
    final opacity = 1 - fade;
    final position = still
        ? flight.hops.toDouble()
        : age / flight.hopTime.inMicroseconds;
    final color = flight.route.internet
        ? MapPalette.internet
        : MapPalette.cluster;

    // Dark under light, so the line shows on every map type.
    final under = Paint()
      ..color = Colors.black.withValues(alpha: 0.45 * opacity)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final line = Paint()
      ..color = color.withValues(alpha: 0.9 * opacity)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i + 1 < stops.length; i++) {
      final from = stops[i], to = stops[i + 1];
      if (from == null || to == null) continue;
      final part = (position - i).clamp(0.0, 1.0);
      if (part == 0) continue;
      final head = Offset.lerp(from, to, part)!;
      canvas.drawLine(from, head, under);
      canvas.drawLine(from, head, line);
      if (part < 1) {
        canvas.drawCircle(head, 6, Paint()..color = Colors.black54);
        canvas.drawCircle(head, 4.5, Paint()..color = color);
        canvas.drawCircle(head, 2, Paint()..color = Colors.white);
      }
    }

    // A ring where the packet was received.
    final last = stops.last;
    if (last != null && fade > 0 && fade < 1) {
      canvas.drawCircle(
        last,
        8 + 16 * fade,
        Paint()
          ..color = color.withValues(alpha: opacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }
  }

  @override
  bool shouldRepaint(_LivePacketPainter oldDelegate) =>
      oldDelegate.camera != camera || oldDelegate.still != still;
}
