import 'package:request_logger/data/request_log_status.dart';

/// Why a captured call failed; the server reply, when there was one, is the entry's response.
final class RequestLogError {
  const RequestLogError({
    required this.type,
    required this.status,
    this.message,
    this.cause,
    this.statusCode,
    this.osErrorCode,
  });

  /// The same request options were sent again before this attempt reached the logger (a retry ahead of it).
  const RequestLogError.retried()
    : this(
        type: retriedType,
        status: RequestLogStatus.failed,
        message: 'Sent again before this attempt reached the logger',
      );

  static const retriedType = 'retried';

  /// The Dio failure kind (`badResponse`, `connectionError`, …) or [retriedType].
  final String type;
  final RequestLogStatus status;
  final String? message;

  /// The underlying error object, JSON-safe and redacted.
  final Object? cause;
  final int? statusCode;
  final int? osErrorCode;

  bool get isNoInternet => status == RequestLogStatus.noInternet;

  bool get isRetried => type == retriedType;
}
