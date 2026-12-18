import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:starter/core/di/service_locator.dart';

/// The only file that imports `get_it`.
class GetItServiceLocator extends ServiceLocator {
  /// Pass `GetIt.asNewInstance()` to get a locator isolated from the global one.
  GetItServiceLocator([GetIt? getIt]) : _getIt = getIt ?? GetIt.instance;

  final GetIt _getIt;

  @override
  void registerSingleton<T extends Object>(
    T Function() create, {
    bool lazy = false,
    String? instanceName,
    FutureOr<void> Function(T instance)? dispose,
  }) {
    if (lazy) {
      _getIt.registerLazySingleton<T>(
        create,
        instanceName: instanceName,
        dispose: dispose,
      );
    } else {
      _getIt.registerSingleton<T>(
        create(),
        instanceName: instanceName,
        dispose: dispose,
      );
    }
  }

  @override
  void registerSingletonAsync<T extends Object>(
    Future<T> Function() create, {
    bool lazy = false,
    String? instanceName,
    Iterable<Type>? dependsOn,
    FutureOr<void> Function(T instance)? dispose,
  }) {
    if (lazy) {
      assert(dependsOn == null, 'A lazy singleton cannot have dependsOn.');

      _getIt.registerLazySingletonAsync<T>(
        create,
        instanceName: instanceName,
        dispose: dispose,
      );
    } else {
      _getIt.registerSingletonAsync<T>(
        create,
        instanceName: instanceName,
        dependsOn: dependsOn?.toList(),
        dispose: dispose,
      );
    }
  }

  @override
  void registerFactory<T extends Object>(
    T Function() create, {
    String? instanceName,
  }) => _getIt.registerFactory<T>(create, instanceName: instanceName);

  @override
  T get<T extends Object>({String? instanceName}) =>
      _getIt.get<T>(instanceName: instanceName);

  @override
  Future<T> getAsync<T extends Object>({String? instanceName}) =>
      _getIt.getAsync<T>(instanceName: instanceName);

  @override
  Future<void> allReady({Duration? timeout}) =>
      _getIt.allReady(timeout: timeout);

  @override
  bool isRegistered<T extends Object>({String? instanceName}) =>
      _getIt.isRegistered<T>(instanceName: instanceName);

  @override
  Future<void> unregister<T extends Object>({String? instanceName}) async {
    await _getIt.unregister<T>(instanceName: instanceName);
  }

  @override
  Future<void> reset() => _getIt.reset();
}
