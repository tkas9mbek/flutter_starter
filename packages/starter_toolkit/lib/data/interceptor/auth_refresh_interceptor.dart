import 'package:dio/dio.dart';

/// On a 401, refreshes the token and replays the request; logs out if refresh fails or the replay is still a 401.
/// A 401 on a request sent before the last refresh only replays, so concurrent 401s share one refresh.
/// Failures go on with `next`, so error interceptors added after this one still see them.
class AuthRefreshInterceptor extends QueuedInterceptor {
  AuthRefreshInterceptor({
    required this.dio,
    this.tryRefreshToken,
    this.logout,
  });

  static const _generationKey = 'starter_toolkit.authRefreshGeneration';

  /// Client that replays the request; must not be the one this interceptor is attached to.
  final Dio dio;

  /// Refreshes the stored token; any non-Dio error it throws logs the user out.
  final Future<void> Function()? tryRefreshToken;

  /// Ends the session; called when refresh fails or the replay is still a 401.
  final Future<void> Function()? logout;

  int _generation = 0;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_generationKey] = _generation;

    return handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    if (tryRefreshToken == null) {
      await logout?.call();

      return handler.next(err);
    }

    try {
      final sentGeneration = err.requestOptions.extra[_generationKey] as int?;
      if (sentGeneration == null || sentGeneration >= _generation) {
        await tryRefreshToken!.call();
        _generation++;
      }
      final refreshedResponse = await dio.fetch(err.requestOptions);

      return handler.resolve(refreshedResponse);
    } on DioException catch (refreshError) {
      if (refreshError.response?.statusCode == 401) {
        await logout?.call();
      }

      return handler.next(refreshError);
    } catch (error, stackTrace) {
      await logout?.call();

      return handler.next(
        DioException(
          requestOptions: err.requestOptions,
          type: DioExceptionType.unknown,
          error: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }
}
