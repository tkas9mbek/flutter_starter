import 'package:dio/dio.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';

/// Signs each request with the stored token; rejects it as a 401 when there is none.
class StoredTokenInterceptor extends Interceptor {
  StoredTokenInterceptor({
    required this.readToken,
    required this.onMissingToken,
  });

  static const _signedKey = 'starter.signedWithStoredToken';

  final Future<String?> Function() readToken;
  final void Function() onMissingToken;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // A caller's header wins (logout sends a captured token); ours is stale on a refresh replay, so sign again.
    if (options.headers.containsKey('Authorization') &&
        options.extra[_signedKey] != true) {
      return handler.next(options);
    }

    final token = await readToken();

    if (token == null) {
      onMissingToken();

      return handler.reject(
        DioException(
          requestOptions: options,
          response: Response<dynamic>(requestOptions: options, statusCode: 401),
          type: DioExceptionType.badResponse,
          error: const UnauthorizedException(),
        ),
      );
    }

    options.headers['Authorization'] = 'Bearer $token';
    options.extra[_signedKey] = true;

    return handler.next(options);
  }
}
