import 'package:starter/core/environment/model/app_environment.dart';
import 'package:starter/core/global/global_variables.dart';

// Replaces an AppEnvironment a previous test left.
Future<void> useEnvironment(AppEnvironment environment) async {
  if (getIt.isRegistered<AppEnvironment>()) {
    await getIt.unregister<AppEnvironment>();
  }

  getIt.registerSingleton<AppEnvironment>(environment);
}
