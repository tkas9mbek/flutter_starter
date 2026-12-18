import 'package:starter/core/di/get_it_service_locator.dart';
import 'package:starter/core/di/service_locator.dart';
import 'package:starter/core/environment/model/app_environment.dart';

// Not final: a test may swap in a fake `ServiceLocator`; app code never reassigns it.
ServiceLocator sl = GetItServiceLocator();

// For DI modules choosing mock or remote sources; elsewhere inject AppEnvironment explicitly.
bool get useMock => sl<AppEnvironment>().useMock;
