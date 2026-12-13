/// The request half of a [RequestLogEntry], stored already redacted and JSON-safe.
final class RequestLogRequest {
  const RequestLogRequest({
    required this.method,
    required this.uri,
    this.headers = const {},
    this.body,
    this.contentType,
    this.connectTimeout,
    this.sendTimeout,
    this.receiveTimeout,
  });

  static const multipartContentType = 'multipart/form-data';

  final String method;

  /// The full URL; hidden query values are already replaced.
  final Uri uri;
  final Map<String, Object?> headers;

  /// A map, a list, text or a `<...>` description; null when nothing was sent.
  final Object? body;
  final String? contentType;
  final Duration? connectTimeout;
  final Duration? sendTimeout;
  final Duration? receiveTimeout;

  /// Query values of [uri]; a repeated name keeps all its values as a list.
  Map<String, Object> get query => {
    for (final MapEntry(:key, :value) in uri.queryParametersAll.entries)
      key: value.length == 1 ? value.single : value,
  };

  bool get isMultipart =>
      contentType?.startsWith(multipartContentType) ?? false;
}
