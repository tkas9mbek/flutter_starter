import 'package:starter/core/di/app_module.dart';
import 'package:starter/core/di/mock_or_prod.dart';
import 'package:starter/core/global/global_variables.dart';
import 'package:starter/features/account/data/api_profile_data_source.dart';
import 'package:starter/features/account/data/mock/mock_profile_data_source.dart';
import 'package:starter/features/account/domain/profile_data_source.dart';
import 'package:starter/features/account/domain/profile_repository.dart';
import 'package:starter/features/account/ui/profile/bloc/user_bloc.dart';
import 'package:starter_toolkit/data/client/api_client.dart';
import 'package:starter_toolkit/data/mock/mock_network_behavior.dart';
import 'package:starter_toolkit/data/repository_executor/raw_repository_executor.dart';
import 'package:starter_toolkit/data/repository_executor/repository_executor_extensions.dart';

class AccountModule extends AppModule {
  @override
  bool get requiresReconfiguration => true;

  @override
  List<Unregister> get unregisterCallbacks => [
    sl.unregisterIfRegistered<UserBloc>,
    sl.unregisterIfRegistered<ProfileRepository>,
    sl.unregisterIfRegistered<ProfileDataSource>,
  ];

  @override
  void register() {
    sl
      ..registerSingleton<ProfileDataSource>(
        mockOrProd(
          mock: () => MockProfileDataSource(sl<MockNetworkBehavior>()),
          prod: () => ApiProfileDataSource(sl<ApiClient>()),
        ),
        lazy: true,
      )
      ..registerSingleton<ProfileRepository>(
        () => ProfileRepository(
          const RawRepositoryExecutor().withErrorHandling().withRetry(
            maxAttempts: 3,
            retryDelay: const Duration(seconds: 2),
          ),
          sl<ProfileDataSource>(),
        ),
        lazy: true,
      )
      ..registerFactory(() => UserBloc(sl<ProfileRepository>()));
  }
}
