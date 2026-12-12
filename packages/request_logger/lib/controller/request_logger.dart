import 'package:dio/dio.dart';
import 'package:request_logger/interceptor/dio_log_interceptor.dart';
import 'package:request_logger/interceptor/log_redaction.dart';

/// Entry point the host app's DI layer touches to enable HTTP log capture.
class RequestLogger {
  const RequestLogger._();

  static Interceptor dioInterceptor() =>
      DioLogInterceptor(redaction: LogRedaction.standard());
}
