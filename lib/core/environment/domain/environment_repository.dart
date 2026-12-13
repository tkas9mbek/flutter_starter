import 'package:starter/core/environment/domain/environment_data_source.dart';
import 'package:starter/core/environment/model/app_environment.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';

typedef OnEnvironmentChanged = Future<void> Function(AppEnvironment);

class EnvironmentRepository {
  const EnvironmentRepository(
    this._environmentDataSource,
    this._onEnvironmentChanged,
  );

  final EnvironmentDataSource _environmentDataSource;
  final OnEnvironmentChanged? _onEnvironmentChanged;

  // Validates before anything is persisted or unregistered, so a refused switch leaves the app as it was.
  Future<void> changeEnvironment(AppEnvironment env) async {
    if (env.hasPlaceholderHost) {
      throw const DevelopmentException();
    }

    await _environmentDataSource.saveEnvName(env.name);
    await _environmentDataSource.clearSecureStorage();

    if (_onEnvironmentChanged != null) {
      await _onEnvironmentChanged(env);
    }
  }

  AppEnvironment getEnvironment() {
    final envName = _environmentDataSource.getEnvName();

    return AppEnvironment.fromName(envName);
  }
}
