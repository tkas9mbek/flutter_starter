import 'package:get_it/get_it.dart';

import '../di/locator.dart';

// Good: configs/ modules register and resolve dependencies.
class TaskModule {
  void register() =>
      getIt.registerLazySingleton<String>(() => '${GetIt.I<int>()}');
}
