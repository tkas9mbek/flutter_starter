/// The server reply of a [RequestLogEntry], stored already redacted and JSON-safe.
final class RequestLogResponse {
  const RequestLogResponse({
    required this.receivedAt,
    this.headers = const {},
    this.statusCode,
    this.statusMessage,
    this.body,
  });

  final DateTime receivedAt;
  final Map<String, Object?> headers;
  final int? statusCode;
  final String? statusMessage;

  /// A map, a list, text or a `<...>` description; null when the server sent nothing.
  final Object? body;
}
