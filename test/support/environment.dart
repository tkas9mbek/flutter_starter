import 'package:starter/core/environment/model/app_environment.dart';
import 'package:starter/core/global/global_variables.dart';

// Replaces an AppEnvironment a previous test left.
Future<void> useEnvironment(AppEnvironment environment) async {
  if (sl.isRegistered<AppEnvironment>()) {
    await sl.unregister<AppEnvironment>();
  }

  sl.registerSingleton<AppEnvironment>(() => environment);
}
