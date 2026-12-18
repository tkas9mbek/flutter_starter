import 'dart:async';

import 'package:flutter/foundation.dart';

typedef Unregister = Future<void> Function();

abstract class AppModule {
  const AppModule();

  bool get requiresReconfiguration => false;

  // One tear-off like `sl.unregisterIfRegistered<TaskRepository>` per type this module registers.
  List<Unregister> get unregisterCallbacks => const [];

  @nonVirtual
  Future<void> registerDependencies() async {
    for (final unregister in unregisterCallbacks) {
      await unregister();
    }

    await register();
  }

  FutureOr<void> register();
}
