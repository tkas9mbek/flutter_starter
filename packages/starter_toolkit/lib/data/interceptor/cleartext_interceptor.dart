import 'package:dio/dio.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';

/// Rejects plain `http://` requests before they leave the app, so a mistyped base URL
/// fails loudly instead of sending tokens unencrypted.
class CleartextInterceptor extends Interceptor {
  const CleartextInterceptor({this.allowedHosts = const {}});

  /// Hosts still reachable over `http://`, e.g. `localhost` for a local backend.
  final Set<String> allowedHosts;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final uri = options.uri;

    if (uri.scheme != 'http' || allowedHosts.contains(uri.host)) {
      return handler.next(options);
    }

    // `true` keeps later error interceptors (mapping, logging) in the loop.
    handler.reject(
      DioException(
        requestOptions: options,
        error: const DevelopmentException(),
        message:
            'Cleartext HTTP to ${uri.host} is blocked: use https or add '
            'the host to CleartextInterceptor.allowedHosts.',
      ),
      true,
    );
  }
}
