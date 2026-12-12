import 'package:dio/dio.dart';
import 'package:starter/core/data/dio_proxy.dart';
import 'package:starter/core/global/core_consts.dart';
import 'package:starter_toolkit/data/interceptor/app_error_interceptor.dart';
import 'package:starter_toolkit/data/interceptor/auth_refresh_interceptor.dart';
import 'package:starter_toolkit/data/interceptor/cleartext_interceptor.dart';

class DioProvider {
  DioProvider({this.authInterceptor, this.tryRefreshToken, this.logout});

  final Interceptor? authInterceptor;
  final Future<void> Function()? tryRefreshToken;
  final Future<void> Function()? logout;

  Dio getDio({
    bool useToken = true,
    Function(DioException)? customDioErrorHandler,
    String? baseUrl,
    List<Interceptor> extraInterceptors = const [],
  }) {
    final baseOptions = BaseOptions(
      receiveDataWhenStatusError: true,
      contentType: 'application/json',
      connectTimeout: const Duration(seconds: CoreConsts.apiTimeoutSeconds),
      receiveTimeout: const Duration(seconds: CoreConsts.apiTimeoutSeconds),
    );
    final dio = Dio(baseOptions)..useProxy();
    final dioWithoutAuthInterceptor = Dio(baseOptions);

    dio.interceptors.add(const CleartextInterceptor());

    if (useToken && authInterceptor != null) {
      dio.interceptors.add(authInterceptor!);
      dioWithoutAuthInterceptor.interceptors.add(authInterceptor!);
    }

    if (useToken && tryRefreshToken != null) {
      dio.interceptors.add(
        AuthRefreshInterceptor(
          dio: dioWithoutAuthInterceptor,
          tryRefreshToken: tryRefreshToken,
          logout: logout,
        ),
      );
    }

    dio.interceptors.add(
      AppErrorInterceptor(
        customDioErrorHandler: (exception) =>
            customDioErrorHandler?.call(exception),
      ),
    );

    dio.interceptors.addAll(extraInterceptors);

    return dio;
  }
}
