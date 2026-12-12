import 'package:dio/dio.dart';
import 'package:request_logger/capture/request_log_body_normalizer.dart';
import 'package:request_logger/gate/request_log_gate.dart';
import 'package:request_logger/interceptor/dio_log_interceptor.dart';
import 'package:request_logger/interceptor/log_redaction.dart';
import 'package:request_logger/store/in_memory_request_log_store.dart';
import 'package:request_logger/store/request_log_store.dart';

/// One request log: the interceptor that fills it and the store the screens read.
final class RequestLogger {
  factory RequestLogger({
    RequestLogGate gate = const RequestLogGate.always(),
    RequestLogBodyNormalizer normalizer = const RequestLogBodyNormalizer(),
    LogRedaction? redaction,
    RequestLogStore? store,
  }) {
    final resolvedStore = store ?? InMemoryRequestLogStore();

    return RequestLogger._(
      store: resolvedStore,
      interceptor: DioLogInterceptor(
        store: resolvedStore,
        gate: gate,
        normalizer: normalizer,
        redaction: redaction ?? LogRedaction.standard(),
      ),
    );
  }

  const RequestLogger._({required this.store, required this.interceptor});

  /// Behind [dioInterceptor] and the screens' default store, so a host wiring only those sees one log.
  static final instance = RequestLogger();

  final RequestLogStore store;

  /// Add it to Dio after every other interceptor.
  final DioLogInterceptor interceptor;

  /// Always the same interceptor: one attempt tracker keeps entry ids unique across Dio clients.
  static Interceptor dioInterceptor() => instance.interceptor;
}
