import 'package:starter/core/global/global_variables.dart';

// For `registerFactory` / `registerLazySingleton`: the mock twin under the mock environment, else the API one.
T Function() mockOrProd<T extends Object>({
  required T Function() mock,
  required T Function() prod,
}) =>
    () => useMock ? mock() : prod();
