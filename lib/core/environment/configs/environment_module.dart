import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:starter/core/di/app_configurator.dart';
import 'package:starter/core/di/app_module.dart';
import 'package:starter/core/environment/data/local_environment_data_source.dart';
import 'package:starter/core/environment/domain/environment_data_source.dart';
import 'package:starter/core/environment/domain/environment_repository.dart';
import 'package:starter/core/environment/model/app_environment.dart';
import 'package:starter/core/global/global_variables.dart';

class EnvironmentModule extends AppModule {
  @override
  void register() {
    sl
      ..registerSingleton<EnvironmentDataSource>(
        () => LocalEnvironmentDataSource(
          sl<SharedPreferences>(),
          sl<FlutterSecureStorage>(),
        ),
        lazy: true,
      )
      ..registerSingleton(
        () => EnvironmentRepository(
          sl<EnvironmentDataSource>(),
          AppConfigurator.reconfigure,
        ),
        lazy: true,
      );

    final initialEnvironment = sl<EnvironmentRepository>().getEnvironment();

    sl.registerSingleton<AppEnvironment>(() => initialEnvironment);
  }
}
