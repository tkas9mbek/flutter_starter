import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:request_logger/controller/request_logger.dart';
import 'package:starter/core/data/dio_provider.dart';
import 'package:starter/core/di/app_module.dart';
import 'package:starter/core/global/global_variables.dart';
import 'package:starter/core/global/instance_names.dart';
import 'package:starter/core/global/storage_keys.dart';
import 'package:starter/features/application/environment/model/app_environment.dart';
import 'package:starter/features/auth/domain/auth_repository.dart';
import 'package:starter_toolkit/data/client/api_client.dart';
import 'package:starter_toolkit/data/client/dio_api_client.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/data/mock/mock_network_behavior.dart';
import 'package:starter_toolkit/data/repository_cache/in_memory_repository_cache.dart';
import 'package:starter_toolkit/data/repository_cache/repository_cache.dart';

class DataModule extends AppModule {
  @override
  bool get requiresReconfiguration => true;

  @override
  List<Unregister> get unregisterCallbacks => [
    unregisterIfRegistered<MockNetworkBehavior>,
    unregisterIfRegistered<RepositoryCache>,
    unregisterIfRegistered<ApiClient>,
    () => unregisterIfRegistered<ApiClient>(
      instanceName: InstanceNames.unauthorized,
    ),
    () => unregisterIfRegistered<Dio>(
      disposingFunction: (dio) => dio.close(force: true),
    ),
    () => unregisterIfRegistered<Dio>(
      instanceName: InstanceNames.unauthorized,
      disposingFunction: (dio) => dio.close(force: true),
    ),
  ];

  @override
  void register() {
    final secureStorage = getIt<FlutterSecureStorage>();
    final authInterceptor = InterceptorsWrapper(
      onRequest: (options, handler) async {
        // An explicit header wins: logout sends the token it captured before
        // clearing storage.
        if (options.headers.containsKey('Authorization')) {
          return handler.next(options);
        }

        final token = await secureStorage.read(
          key: SecureStorageKeys.jwtTokenKey,
        );

        if (token == null) {
          if (getIt.isRegistered<AuthRepository>()) {
            unawaited(getIt<AuthRepository>().logout());
          }

          return handler.reject(
            DioException(
              requestOptions: options,
              response: Response<dynamic>(
                requestOptions: options,
                statusCode: 401,
              ),
              type: DioExceptionType.badResponse,
              error: const UnauthorizedException(),
            ),
          );
        }

        options.headers['Authorization'] = 'Bearer $token';

        return handler.next(options);
      },
    );

    final dioProvider = DioProvider(
      authInterceptor: authInterceptor,
      logout: () async => getIt.get<AuthRepository>().logout(),
    );

    final env = getIt<AppEnvironment>();

    final requestLoggerInterceptors = env.showBanner
        ? [RequestLogger.dioInterceptor()]
        : const <Interceptor>[];

    // Template guard: the placeholder consts in CoreConsts must be replaced
    // before any real backend is used. Debug-only by design — the mock
    // environment stays runnable out of the box.
    assert(
      env.useMock || !env.baseUrl.contains('example.com'),
      'CoreConsts.prodBaseUrl / devBaseUrl still contain the example.com '
      'placeholder. Replace them with your backend hosts before running '
      "the '${env.name}' environment.",
    );

    getIt
      // The one place to tune mock latency / failure rate for every twin.
      ..registerSingleton<MockNetworkBehavior>(const MockNetworkBehavior())
      // Shared by every repository that caches; emptied on environment switch.
      ..registerLazySingleton<RepositoryCache>(InMemoryRepositoryCache.new)
      ..registerSingleton<Dio>(
        dioProvider.getDio(
          useToken: false,
          extraInterceptors: requestLoggerInterceptors,
        ),
        instanceName: InstanceNames.unauthorized,
      )
      ..registerSingleton<Dio>(
        dioProvider.getDio(
          useToken: true,
          extraInterceptors: requestLoggerInterceptors,
        ),
      )
      ..registerFactory<ApiClient>(
        () => DioApiClient(
          dio: getIt<Dio>(instanceName: InstanceNames.unauthorized),
          baseUrl: env.baseApiUrl,
        ),
        instanceName: InstanceNames.unauthorized,
      )
      ..registerFactory<ApiClient>(
        () => DioApiClient(dio: getIt<Dio>(), baseUrl: env.baseApiUrl),
      );
  }
}
