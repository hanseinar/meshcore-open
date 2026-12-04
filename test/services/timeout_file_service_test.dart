import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/services/timeout_file_service.dart';

class _FakeResponse implements FileServiceResponse {
  @override
  Stream<List<int>> get content => Stream.value(Uint8List(0));

  @override
  int? get contentLength => 0;

  @override
  String? get eTag => null;

  @override
  String get fileExtension => '.png';

  @override
  int get statusCode => 200;

  @override
  DateTime get validTill => DateTime(2100);
}

class _FakeService extends FileService {
  final Future<FileServiceResponse> Function() respond;
  final requests = <String, Map<String, String>?>{};

  _FakeService(this.respond);

  @override
  Future<FileServiceResponse> get(String url, {Map<String, String>? headers}) {
    requests[url] = headers;
    return respond();
  }
}

void main() {
  test('a server that never answers times out', () async {
    final inner = _FakeService(() => Completer<FileServiceResponse>().future);
    final service = TimeoutFileService(
      inner: inner,
      timeout: const Duration(milliseconds: 50),
    );
    await expectLater(
      service.get('https://tile.example/1/2/3.png'),
      throwsA(isA<TimeoutException>()),
    );
  });

  test('a prompt answer passes through with its headers', () async {
    final inner = _FakeService(() async => _FakeResponse());
    final service = TimeoutFileService(inner: inner);
    final response = await service.get(
      'https://tile.example/1/2/3.png',
      headers: {'User-Agent': 'test'},
    );
    expect(response.statusCode, 200);
    expect(inner.requests['https://tile.example/1/2/3.png'], {
      'User-Agent': 'test',
    });
  });

  test('keeps the concurrency limit it is given', () {
    expect(TimeoutFileService().concurrentFetches, 10);
    expect(TimeoutFileService(concurrentFetches: 4).concurrentFetches, 4);
  });
}
