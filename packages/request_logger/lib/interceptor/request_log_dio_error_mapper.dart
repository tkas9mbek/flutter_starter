import 'dart:io';

import 'package:dio/dio.dart';
import 'package:request_logger/capture/request_log_value_converter.dart';
import 'package:request_logger/data/request_log_error.dart';
import 'package:request_logger/data/request_log_status.dart';
import 'package:request_logger/interceptor/request_log_dio_mapper.dart';

/// Turns a [DioException] into a [RequestLogError] without knowing the host's own exception types.
final class RequestLogDioErrorMapper {
  const RequestLogDioErrorMapper(this._mapper);

  // Host lookup failed (7 Android, 8 iOS), network down or unreachable (50, 51, 100, 101), aborted (103).
  static const _offlineOsCodes = {7, 8, 50, 51, 100, 101, 103};

  final RequestLogDioMapper _mapper;

  RequestLogError mapError(DioException error) {
    final cause = error.error;
    final osErrorCode = cause is SocketException
        ? cause.osError?.errorCode
        : null;
    final message =
        error.message ??
        (cause == null ? null : RequestLogValueConverter.describe(cause));
    final mappedCause = cause == null ? null : _mapper.mapBody(cause);

    return RequestLogError(
      type: error.type.name,
      status: _status(error, osErrorCode),
      message: message == null
          ? null
          : _hideUrl(error, '${_mapper.redactor.redactBody(message)}'),
      cause: mappedCause is String ? _hideUrl(error, mappedCause) : mappedCause,
      statusCode: error.response?.statusCode,
      osErrorCode: osErrorCode,
    );
  }

  // An error text may quote the request URL, whose query values the redactor hides only by field name.
  String _hideUrl(DioException error, String text) {
    final uri = error.requestOptions.uri;

    return text.replaceAll('$uri', '${_mapper.redactor.redactUri(uri)}');
  }

  RequestLogStatus _status(DioException error, int? osErrorCode) {
    if (error.type == DioExceptionType.cancel) {
      return RequestLogStatus.cancelled;
    }

    if (_isNoInternet(error, osErrorCode)) {
      return RequestLogStatus.noInternet;
    }

    final code = error.response?.statusCode;

    return code != null && code >= 400
        ? RequestLogStatus.ofHttpCode(code)
        : RequestLogStatus.failed;
  }

  // A refused connection or a TLS failure reached the network, so only lookup, route and connect failures count.
  bool _isNoInternet(DioException error, int? osErrorCode) {
    if (error.response != null) {
      return false;
    }

    final cause = error.error;

    if (cause is SocketException) {
      return _offlineOsCodes.contains(osErrorCode) ||
          cause.message.contains('Failed host lookup');
    }

    return error.type == DioExceptionType.connectionTimeout ||
        (error.type == DioExceptionType.connectionError &&
            cause is! TlsException);
  }
}
