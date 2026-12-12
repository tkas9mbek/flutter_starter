import 'package:dio/dio.dart';
import 'package:request_logger/capture/request_log_attempt_tracker.dart';
import 'package:request_logger/capture/request_log_body_normalizer.dart';
import 'package:request_logger/data/request_log_error.dart';
import 'package:request_logger/gate/request_log_gate.dart';
import 'package:request_logger/interceptor/log_redaction.dart';
import 'package:request_logger/interceptor/log_redactor.dart';
import 'package:request_logger/interceptor/request_log_dio_error_mapper.dart';
import 'package:request_logger/interceptor/request_log_dio_mapper.dart';
import 'package:request_logger/store/request_log_store.dart';

/// Mirrors every Dio call into a [RequestLogStore], redacted before it is stored.
///
/// Add it LAST so it sees the final request and the final response or error. Logging never breaks a call:
/// every capture is guarded and the handler always continues, exactly once.
final class DioLogInterceptor extends Interceptor {
  /// [redaction] defaults to [LogRedaction.standard]; [hiddenHeaders] and
  /// [hiddenFields] are exact names hidden on top of it.
  DioLogInterceptor({
    required RequestLogStore store,
    this._gate = const RequestLogGate.always(),
    RequestLogBodyNormalizer normalizer = const RequestLogBodyNormalizer(),
    List<String> hiddenHeaders = const [],
    List<String> hiddenFields = const [],
    LogRedaction? redaction,
  }) : _attempts = RequestLogAttemptTracker(store),
       _mapper = RequestLogDioMapper(
         redactor: LogRedactor(
           (redaction ?? LogRedaction.standard()).withHidden(
             headers: hiddenHeaders,
             fields: hiddenFields,
           ),
         ),
         normalizer: normalizer,
       );

  final RequestLogAttemptTracker _attempts;
  final RequestLogGate _gate;
  final RequestLogDioMapper _mapper;
  late final _errorMapper = RequestLogDioErrorMapper(_mapper);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // A retry ahead of this interceptor re-sends the options before the previous attempt reached it.
    _attempts.close(
      options,
      (entry, duration) => entry.complete(
        duration: duration,
        error: const RequestLogError.retried(),
      ),
    );
    await _open(options);
    handler.next(options);
  }

  @override
  void onResponse(
    Response<Object?> response,
    ResponseInterceptorHandler handler,
  ) {
    _attempts.close(
      response.requestOptions,
      (entry, duration) => entry.complete(
        duration: duration,
        response: _mapper.mapResponse(response),
      ),
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _attempts.close(err.requestOptions, (entry, duration) {
      final response = err.response;

      return entry.complete(
        duration: duration,
        response: response == null ? null : _mapper.mapResponse(response),
        error: _errorMapper.mapError(err),
      );
    });
    handler.next(err);
  }

  /// A failing gate counts as closed.
  Future<void> _open(RequestOptions options) async {
    try {
      if (await _gate.isEnabled()) {
        _attempts.open(options, _mapper.mapRequest(options));
      } else {
        _attempts.skip(options);
      }
    } catch (_) {
      // A capture failure must not cost the user the request.
    }
  }
}
