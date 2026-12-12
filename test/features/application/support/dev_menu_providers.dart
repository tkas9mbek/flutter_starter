import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:starter/features/application/environment/domain/environment_data_source.dart';
import 'package:starter/features/application/environment/domain/environment_repository.dart';
import 'package:starter/features/application/environment/model/app_environment.dart';
import 'package:starter/features/application/environment/ui/dev_menu/bloc/dev_text_scale_cubit.dart';
import 'package:starter/features/application/environment/ui/switcher/bloc/environment_cubit.dart';
import 'package:starter/features/settings/data/local_settings_data_source.dart';
import 'package:starter/features/settings/domain/settings_repository.dart';
import 'package:starter/features/settings/ui/language/bloc/language_cubit.dart';
import 'package:starter/features/settings/ui/theme/bloc/theme_cubit.dart';

class _FixedEnvironmentDataSource implements EnvironmentDataSource {
  const _FixedEnvironmentDataSource(this._environment);

  final AppEnvironment _environment;

  @override
  String? getEnvName() => _environment.name;

  @override
  Future<void> saveEnvName(String url) async {}

  @override
  Future<void> clearSecureStorage() async {}
}

/// Provides every cubit the dev menu reads, as `Application` does.
/// Pass [preferences] from `SharedPreferences.setMockInitialValues`.
Widget provideDevMenuCubits({
  required SharedPreferences preferences,
  required Widget child,
  AppEnvironment? environment,
}) {
  final settingsRepository = SettingsRepository(
    LocalSettingsDataSource(preferences),
  );
  final environmentRepository = EnvironmentRepository(
    _FixedEnvironmentDataSource(environment ?? AppEnvironment.mock()),
    null,
  );

  return MultiBlocProvider(
    providers: [
      BlocProvider<EnvironmentCubit>(
        create: (_) => EnvironmentCubit(environmentRepository),
      ),
      BlocProvider<ThemeCubit>(create: (_) => ThemeCubit(settingsRepository)),
      BlocProvider<LanguageCubit>(
        create: (_) => LanguageCubit(settingsRepository),
      ),
      BlocProvider<DevTextScaleCubit>(create: (_) => DevTextScaleCubit()),
    ],
    child: child,
  );
}
