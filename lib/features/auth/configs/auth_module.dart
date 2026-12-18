import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:starter/core/di/app_module.dart';
import 'package:starter/core/di/mock_or_prod.dart';
import 'package:starter/core/global/global_variables.dart';
import 'package:starter/core/global/instance_names.dart';
import 'package:starter/features/auth/data/api_auth_authorized_data_source.dart';
import 'package:starter/features/auth/data/api_auth_unauthorized_data_source.dart';
import 'package:starter/features/auth/data/mock/mock_auth_authorized_data_source.dart';
import 'package:starter/features/auth/data/mock/mock_auth_unauthorized_data_source.dart';
import 'package:starter/features/auth/data/secure_auth_local_data_source.dart';
import 'package:starter/features/auth/domain/auth_authorized_data_source.dart';
import 'package:starter/features/auth/domain/auth_local_data_source.dart';
import 'package:starter/features/auth/domain/auth_repository.dart';
import 'package:starter/features/auth/domain/auth_unauthorized_data_source.dart';
import 'package:starter/features/auth/ui/login/bloc/login_bloc.dart';
import 'package:starter/features/auth/ui/otp/bloc/otp_bloc.dart';
import 'package:starter/features/auth/ui/register/bloc/registration_bloc.dart';
import 'package:starter_toolkit/data/client/api_client.dart';
import 'package:starter_toolkit/data/mock/mock_network_behavior.dart';
import 'package:starter_toolkit/data/repository_executor/raw_repository_executor.dart';
import 'package:starter_toolkit/data/repository_executor/repository_executor_extensions.dart';

class AuthModule extends AppModule {
  @override
  bool get requiresReconfiguration => true;

  @override
  List<Unregister> get unregisterCallbacks => [
    sl.unregisterIfRegistered<LoginBloc>,
    sl.unregisterIfRegistered<RegistrationBloc>,
    sl.unregisterIfRegistered<OtpBloc>,
    sl.unregisterIfRegistered<AuthRepository>,
    sl.unregisterIfRegistered<AuthLocalDataSource>,
    sl.unregisterIfRegistered<AuthUnauthorizedDataSource>,
    sl.unregisterIfRegistered<AuthAuthorizedDataSource>,
  ];

  @override
  void register() {
    sl
      ..registerSingleton<AuthAuthorizedDataSource>(
        mockOrProd(
          mock: () => MockAuthAuthorizedDataSource(sl<MockNetworkBehavior>()),
          prod: () => ApiAuthAuthorizedDataSource(sl<ApiClient>()),
        ),
        lazy: true,
      )
      ..registerSingleton<AuthUnauthorizedDataSource>(
        mockOrProd(
          mock: () => MockAuthUnauthorizedDataSource(sl<MockNetworkBehavior>()),
          prod: () => ApiAuthUnauthorizedDataSource(
            sl<ApiClient>(instanceName: InstanceNames.unauthorized),
          ),
        ),
        lazy: true,
      )
      ..registerSingleton<AuthLocalDataSource>(
        () => SecureAuthLocalDataSource(
          sl<FlutterSecureStorage>(),
          sl<SharedPreferences>(),
        ),
        lazy: true,
      )
      ..registerSingleton<AuthRepository>(
        () => AuthRepository(
          const RawRepositoryExecutor().withErrorHandling(),
          sl<AuthAuthorizedDataSource>(),
          sl<AuthUnauthorizedDataSource>(),
          sl<AuthLocalDataSource>(),
        ),
        lazy: true,
        dispose: (repository) => repository.dispose(),
      )
      ..registerFactory(() => LoginBloc(sl<AuthRepository>()))
      ..registerFactory(() => RegistrationBloc(sl<AuthRepository>()))
      ..registerFactory(() => OtpBloc(sl<AuthRepository>()));
  }
}
