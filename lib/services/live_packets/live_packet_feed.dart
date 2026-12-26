import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import 'live_route.dart';
import 'live_socket.dart';

const String meshviewHost = 'meshview.info-web.no';

typedef LiveSocketOpener =
    Future<Stream<dynamic>> Function(
      Uri uri, {
      required void Function(void Function() close) onOpen,
    });

/// Packets as they are heard: by the user's own radio (RF) and by the
/// observers behind MeshView (internet). Holds no connection until [update]
/// asks for one.
class LivePacketFeed extends ChangeNotifier {
  static const Duration _firstRetry = Duration(seconds: 5);
  static const Duration _longestRetry = Duration(minutes: 1);
  static const Duration _connectTimeout = Duration(seconds: 15);

  final Stream<Uint8List> radioFrames;
  final LiveNodeIndex Function() radioNodes;
  final LatLng? Function() selfPosition;
  final http.Client Function() _newClient;
  final LiveSocketOpener _openSocket;

  final StreamController<LiveRoute> _routes = StreamController.broadcast();
  StreamSubscription<Uint8List>? _radio;
  StreamSubscription<dynamic>? _meshview;
  void Function()? _closeSocket;
  Timer? _retry;
  Duration _retryDelay = _firstRetry;
  bool _internet = false;
  bool _internetFailed = false;
  // Bumped on every stop, so a connection still being made is dropped.
  int _generation = 0;
  bool _disposed = false;

  LivePacketFeed({
    required this.radioFrames,
    required this.radioNodes,
    required this.selfPosition,
    http.Client Function()? newClient,
    LiveSocketOpener? openSocket,
  }) : _newClient = newClient ?? http.Client.new,
       _openSocket = openSocket ?? openLiveSocket;

  Stream<LiveRoute> get routes => _routes.stream;

  /// MeshView was asked for but cannot be reached right now.
  bool get internetFailed => _internetFailed;

  void update({required bool radio, required bool internet}) {
    if (_disposed) return;
    if (radio) {
      _radio ??= radioFrames.listen((frame) {
        _emit(
          liveRouteFromRadio(frame, nodes: radioNodes(), self: selfPosition()),
        );
      });
    } else {
      unawaited(_radio?.cancel());
      _radio = null;
    }
    if (internet == _internet) return;
    _internet = internet;
    _retryDelay = _firstRetry;
    if (internet) {
      unawaited(_connect());
    } else {
      _disconnect();
      _setFailed(false);
    }
  }

  Future<void> _connect() async {
    final generation = ++_generation;
    bool current() => !_disposed && generation == _generation;
    final client = _newClient();
    try {
      final response = await client
          .get(Uri.https(meshviewHost, '/api/nodes', {'limit': '2000'}))
          .timeout(_connectTimeout);
      if (!current()) return;
      if (response.statusCode != 200) {
        throw http.ClientException('MeshView: ${response.statusCode}');
      }
      final nodes = meshviewNodeIndex(response.body);
      final stream = await _openSocket(
        Uri(scheme: 'wss', host: meshviewHost, path: '/ws'),
        onOpen: (close) {
          if (current()) {
            _closeSocket = close;
          } else {
            close();
          }
        },
      ).timeout(_connectTimeout);
      if (!current()) return;
      _retryDelay = _firstRetry;
      _setFailed(false);
      _meshview = stream.listen(
        (message) {
          if (message is! String) return;
          _emit(liveRouteFromMeshview(message, nodes: nodes));
        },
        onError: (_) => _lost(generation),
        onDone: () => _lost(generation),
        cancelOnError: true,
      );
    } catch (_) {
      _lost(generation);
    } finally {
      client.close();
    }
  }

  void _lost(int generation) {
    if (_disposed || generation != _generation) return;
    _disconnect();
    _setFailed(true);
    _retry = Timer(_retryDelay, () => unawaited(_connect()));
    final next = _retryDelay * 2;
    _retryDelay = next > _longestRetry ? _longestRetry : next;
  }

  void _disconnect() {
    _generation++;
    _retry?.cancel();
    _retry = null;
    unawaited(_meshview?.cancel());
    _meshview = null;
    _closeSocket?.call();
    _closeSocket = null;
  }

  void _emit(LiveRoute? route) {
    if (route != null && !_routes.isClosed) _routes.add(route);
  }

  void _setFailed(bool value) {
    if (value == _internetFailed) return;
    _internetFailed = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _disconnect();
    unawaited(_radio?.cancel());
    unawaited(_routes.close());
    super.dispose();
  }
}
