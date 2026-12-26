/// Browsers cannot read MeshView's stream from another site.
const bool liveSocketSupported = false;

Future<Stream<dynamic>> openLiveSocket(
  Uri uri, {
  required void Function(void Function() close) onOpen,
}) => throw UnsupportedError('Live socket');
