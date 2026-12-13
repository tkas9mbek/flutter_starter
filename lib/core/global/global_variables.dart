import 'package:get_it/get_it.dart';
import 'package:starter/core/environment/model/app_environment.dart';

final getIt = GetIt.instance;

// For DI modules choosing mock or remote sources; elsewhere inject AppEnvironment explicitly.
bool get useMock => getIt<AppEnvironment>().useMock;
