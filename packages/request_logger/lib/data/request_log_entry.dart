import 'package:request_logger/data/request_log_error.dart';
import 'package:request_logger/data/request_log_request.dart';
import 'package:request_logger/data/request_log_response.dart';
import 'package:request_logger/data/request_log_status.dart';

/// One captured HTTP attempt: its request plus the response and/or error once it ends.
final class RequestLogEntry {
  const RequestLogEntry({
    required this.id,
    required this.startedAt,
    required this.request,
    this.response,
    this.error,
    this.duration,
  });

  /// Unique per attempt, so a retried request is a separate entry.
  final int id;
  final DateTime startedAt;
  final RequestLogRequest request;
  final RequestLogResponse? response;
  final RequestLogError? error;

  /// Null while the call is in flight.
  final Duration? duration;

  bool get isPending => response == null && error == null;

  int? get statusCode => response?.statusCode ?? error?.statusCode;

  RequestLogStatus get status => switch ((error, response)) {
    (final error?, _) => error.status,
    (null, final response?) => RequestLogStatus.ofHttpCode(response.statusCode),
    (null, null) => RequestLogStatus.sending,
  };

  /// Case-insensitive search over the method, the full URL and the status code; a blank query matches all.
  bool matches(String query) {
    final needle = query.trim().toLowerCase();

    if (needle.isEmpty) {
      return true;
    }

    final haystack = '${request.method} ${request.uri} ${statusCode ?? ''}';

    return haystack.toLowerCase().contains(needle);
  }

  /// The finished copy of this entry; the store swaps it in by [id].
  RequestLogEntry complete({
    required Duration duration,
    RequestLogResponse? response,
    RequestLogError? error,
  }) => RequestLogEntry(
    id: id,
    startedAt: startedAt,
    request: request,
    response: response,
    error: error,
    duration: duration,
  );
}
