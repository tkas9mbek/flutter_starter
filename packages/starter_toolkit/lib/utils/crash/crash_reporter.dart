import 'package:firebase_crashlytics/firebase_crashlytics.dart';

/// Reports errors to a crash-monitoring backend. Code such as `ErrorHandlingExecutor` reports through the
/// [crashReporter] global, so tests and runs before Firebase initializes keep the no-op default.
abstract class CrashReporter {
  const CrashReporter();

  Future<void> recordError(
    Object error,
    StackTrace stackTrace, {
    String? reason,
    bool fatal = false,
  });
}

/// Drops every report; the default until bootstrap installs a real reporter.
class NoopCrashReporter extends CrashReporter {
  const NoopCrashReporter();

  @override
  Future<void> recordError(
    Object error,
    StackTrace stackTrace, {
    String? reason,
    bool fatal = false,
  }) async {}
}

/// Sends reports to Firebase Crashlytics; install it only after Firebase initializes.
class FirebaseCrashReporter extends CrashReporter {
  const FirebaseCrashReporter();

  @override
  Future<void> recordError(
    Object error,
    StackTrace stackTrace, {
    String? reason,
    bool fatal = false,
  }) {
    return FirebaseCrashlytics.instance.recordError(
      error,
      stackTrace,
      reason: reason,
      fatal: fatal,
    );
  }
}

/// Set once during app bootstrap, right after Firebase initializes successfully. Defaults to a
/// no-op so code that can run before bootstrap (and every unit test) never touches Firebase.
CrashReporter crashReporter = const NoopCrashReporter();
