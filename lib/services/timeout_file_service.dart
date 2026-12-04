import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// A cache-manager file service that gives up on a download after [timeout].
///
/// The cache manager runs at most [concurrentFetches] downloads at once and
/// the default HTTP service never times out. When a tile server stops
/// answering, its requests hold every slot until the operating system drops
/// the connection, often minutes later, and tiles from every other map source
/// wait behind them. Timing out frees the slot; the map retries the tile.
class TimeoutFileService extends FileService {
  final FileService _inner;
  final Duration timeout;

  TimeoutFileService({
    FileService? inner,
    this.timeout = const Duration(seconds: 15),
    int concurrentFetches = 10,
  }) : _inner = inner ?? HttpFileService() {
    this.concurrentFetches = concurrentFetches;
  }

  @override
  Future<FileServiceResponse> get(String url, {Map<String, String>? headers}) {
    return _inner.get(url, headers: headers).timeout(timeout);
  }
}
