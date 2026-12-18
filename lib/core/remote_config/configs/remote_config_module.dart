import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:starter/core/di/app_module.dart';
import 'package:starter/core/global/firebase_config.dart';
import 'package:starter/core/global/global_variables.dart';
import 'package:starter/core/remote_config/data/firebase_remote_config_data_source.dart';
import 'package:starter/core/remote_config/data/mock/mock_remote_config_data_source.dart';
import 'package:starter/core/remote_config/domain/remote_config_data_source.dart';
import 'package:starter/core/remote_config/domain/remote_config_registry.dart';
import 'package:starter/core/remote_config/domain/remote_config_repository.dart';
import 'package:starter/core/remote_config/model/remote_config_entry.dart';
import 'package:starter/core/remote_config/model/remote_general_settings.dart';
import 'package:starter/core/remote_config/model/remote_phone_codes.dart';
import 'package:starter/core/remote_config/ui/config/bloc/remote_configs_bloc.dart';
import 'package:starter_toolkit/data/mock/mock_network_behavior.dart';
import 'package:starter_toolkit/data/repository_executor/raw_repository_executor.dart';
import 'package:starter_toolkit/data/repository_executor/repository_executor_extensions.dart';

class RemoteConfigModule extends AppModule {
  @override
  bool get requiresReconfiguration => true;

  @override
  List<Unregister> get unregisterCallbacks => [
    sl.unregisterIfRegistered<RemoteConfigsBloc<RemoteGeneralSettings>>,
    sl.unregisterIfRegistered<RemoteConfigsBloc<RemotePhoneCodes>>,
    sl.unregisterIfRegistered<RemoteConfigRepository>,
    sl.unregisterIfRegistered<RemoteConfigDataSource>,
    sl.unregisterIfRegistered<RemoteConfigRegistry>,
  ];

  @override
  Future<void> register() async {
    final generalDefault = await _loadDefault(
      'assets/remote_config/general.json',
      RemoteGeneralSettings.fromJson,
    );
    final phoneCodesDefault = await _loadDefault(
      'assets/remote_config/phone_code.json',
      RemotePhoneCodes.fromJson,
    );

    sl
      ..registerSingleton<RemoteConfigRegistry>(
        () => RemoteConfigRegistry([
          RemoteConfigDescriptor<RemoteGeneralSettings>(
            key: 'general',
            fromJson: RemoteGeneralSettings.fromJson,
            defaultValue: generalDefault,
          ),
          RemoteConfigDescriptor<RemotePhoneCodes>(
            key: 'phone_code',
            fromJson: RemotePhoneCodes.fromJson,
            defaultValue: phoneCodesDefault,
          ),
        ]),
        lazy: true,
      )
      ..registerSingleton<RemoteConfigDataSource>(() {
        // Firebase path is an example — see FirebaseConfig.
        if (useMock || !FirebaseConfig.enabled) {
          return MockRemoteConfigDataSource(
            sl<RemoteConfigRegistry>(),
            sl<MockNetworkBehavior>(),
          );
        }

        return FirebaseRemoteConfigDataSource(
          FirebaseRemoteConfig.instance,
          sl<RemoteConfigRegistry>(),
        );
      }, lazy: true)
      ..registerSingleton<RemoteConfigRepository>(
        () => RemoteConfigRepository(
          const RawRepositoryExecutor().withErrorHandling().withRetry(
            maxAttempts: 3,
            retryDelay: const Duration(seconds: 2),
          ),
          sl<RemoteConfigDataSource>(),
        ),
        lazy: true,
      )
      ..registerFactory<RemoteConfigsBloc<RemoteGeneralSettings>>(
        () => RemoteConfigsBloc<RemoteGeneralSettings>(
          sl<RemoteConfigRepository>(),
        ),
      )
      ..registerFactory<RemoteConfigsBloc<RemotePhoneCodes>>(
        () => RemoteConfigsBloc<RemotePhoneCodes>(sl<RemoteConfigRepository>()),
      );
  }

  Future<T> _loadDefault<T extends RemoteConfigEntry>(
    String assetPath,
    T Function(Map<String, dynamic> json) fromJson,
  ) async {
    final raw = await rootBundle.loadString(assetPath);

    return fromJson(RemoteConfigDescriptor.decodeJson(raw));
  }
}
