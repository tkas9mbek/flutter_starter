import 'dart:typed_data';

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
    List<Interceptor> extraInterceptors = const [],
  }) {
    final baseOptions = BaseOptions(
      receiveDataWhenStatusError: true,
      contentType: 'application/json',
      connectTimeout: const Duration(seconds: CoreConsts.apiTimeoutSeconds),
      receiveTimeout: const Duration(seconds: CoreConsts.apiTimeoutSeconds),
    );
    final dio = Dio(baseOptions)..useProxy();

    dio.interceptors.add(const CleartextInterceptor());

    if (useToken && authInterceptor != null) {
      dio.interceptors.add(authInterceptor!);
    }

    if (useToken && tryRefreshToken != null) {
      final replayDio = Dio(baseOptions)
        ..httpClientAdapter = _OwnerAdapter(dio);

      if (authInterceptor != null) {
        replayDio.interceptors.add(authInterceptor!);
      }

      replayDio.interceptors.addAll(extraInterceptors);

      dio.interceptors.add(
        AuthRefreshInterceptor(
          dio: replayDio,
          tryRefreshToken: tryRefreshToken,
          logout: logout,
        ),
      );
    }

    dio.interceptors
      ..add(const AppErrorInterceptor())
      ..addAll(extraInterceptors);

    return dio;
  }
}

// Sends through the owner's adapter, so a replay uses its proxy and is closed together with it.
class _OwnerAdapter implements HttpClientAdapter {
  _OwnerAdapter(this._owner);

  final Dio _owner;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => _owner.httpClientAdapter.fetch(options, requestStream, cancelFuture);

  @override
  void close({bool force = false}) {}
}
