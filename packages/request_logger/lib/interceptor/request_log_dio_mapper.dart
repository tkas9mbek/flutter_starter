import 'package:dio/dio.dart';
import 'package:request_logger/capture/request_log_body_normalizer.dart';
import 'package:request_logger/data/request_log_request.dart';
import 'package:request_logger/data/request_log_response.dart';
import 'package:request_logger/interceptor/log_redactor.dart';

/// Turns Dio request options and responses into redacted, JSON-safe log parts.
final class RequestLogDioMapper {
  const RequestLogDioMapper({
    required this.redactor,
    required this._normalizer,
  });

  final LogRedactor redactor;
  final RequestLogBodyNormalizer _normalizer;

  RequestLogRequest mapRequest(RequestOptions options) {
    final data = options.data;
    // Dio sets the multipart content type only after the interceptors ran.
    final contentType = data is FormData
        ? RequestLogRequest.multipartContentType
        : options.contentType;

    return RequestLogRequest(
      method: options.method,
      uri: redactor.redactUri(options.uri),
      headers: redactor.redactHeaders(options.headers),
      body: mapBody(
        data,
        contentType: contentType,
        contentLength: _contentLength(
          options.headers[Headers.contentLengthHeader],
        ),
      ),
      contentType: contentType,
      connectTimeout: options.connectTimeout,
      sendTimeout: options.sendTimeout,
      receiveTimeout: options.receiveTimeout,
    );
  }

  RequestLogResponse mapResponse(Response<Object?> response) {
    final headers = response.headers;

    return RequestLogResponse(
      receivedAt: DateTime.now(),
      headers: redactor.redactHeaders(headers.map),
      statusCode: response.statusCode,
      statusMessage: response.statusMessage,
      body: mapBody(
        response.data,
        contentType: headers[Headers.contentTypeHeader]?.firstOrNull,
        contentLength: _contentLength(
          headers[Headers.contentLengthHeader]?.firstOrNull,
        ),
      ),
    );
  }

  /// Normalizes, redacts, then caps a body.
  Object? mapBody(Object? data, {String? contentType, int? contentLength}) {
    final normalized = _normalizer.normalize(
      data,
      contentType: contentType,
      contentLength: contentLength,
    );

    return _normalizer.truncate(redactor.redactBody(normalized));
  }

  static int? _contentLength(Object? header) =>
      header == null ? null : int.tryParse('$header');
}
