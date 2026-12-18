import 'dart:async';

/// Registers and resolves dependencies. The app talks to this, never to a locator package, so the backend can be
/// swapped and tests can fake it. Use it only where `docs/rules/code_standards.md` allows a lookup (UI, `configs/`).
abstract class ServiceLocator {
  /// One shared instance built by [create]: right away, or on the first read when [lazy].
  /// [dispose] runs when the registration is unregistered or on [reset]; close streams, clients and controllers there.
  void registerSingleton<T extends Object>(
    T Function() create, {
    bool lazy = false,
    String? instanceName,
    FutureOr<void> Function(T instance)? dispose,
  });

  /// Like [registerSingleton] for an instance that needs async setup. Read it with [getAsync], or wait for every
  /// eager one with [allReady]. A lazy one starts on the first [getAsync], and cannot have [dependsOn].
  /// [dependsOn] lists the types that must finish before this one starts.
  void registerSingletonAsync<T extends Object>(
    Future<T> Function() create, {
    bool lazy = false,
    String? instanceName,
    Iterable<Type>? dependsOn,
    FutureOr<void> Function(T instance)? dispose,
  });

  /// A new instance on every read.
  void registerFactory<T extends Object>(
    T Function() create, {
    String? instanceName,
  });

  T get<T extends Object>({String? instanceName});

  /// `sl<Dio>()` reads like `sl.get<Dio>()`.
  T call<T extends Object>({String? instanceName}) =>
      get<T>(instanceName: instanceName);

  /// The only way to read a lazy async singleton; waits for an eager one to finish.
  Future<T> getAsync<T extends Object>({String? instanceName});

  /// Completes when every eager async singleton has finished.
  Future<void> allReady({Duration? timeout});

  bool isRegistered<T extends Object>({String? instanceName});

  /// Removes the registration and runs its `dispose`. Throws when nothing is registered.
  Future<void> unregister<T extends Object>({String? instanceName});

  /// [unregister] that does nothing when nothing is registered.
  Future<void> unregisterIfRegistered<T extends Object>({
    String? instanceName,
  }) async {
    if (isRegistered<T>(instanceName: instanceName)) {
      await unregister<T>(instanceName: instanceName);
    }
  }

  /// Unregisters everything, running each `dispose`.
  Future<void> reset();
}
