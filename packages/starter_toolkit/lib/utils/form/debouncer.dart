// ignore_for_file: prefer_initializing_formals

import 'dart:async';

/// Delays a callback until [delay] has passed without a new trigger.
/// Construct with a fixed [callback] and trigger via [notify], or pass one per call via [call]; [dispose] cancels.
class Debouncer {
  Debouncer({
    this.delay = const Duration(milliseconds: 300),
    void Function()? callback,
  }) : _callback = callback;

  /// Quiet time after the last trigger before the callback runs.
  final Duration delay;

  void Function()? _callback;
  Timer? _timer;

  /// Restarts the timer for the constructor-provided callback.
  void notify() {
    final callback = _callback;
    if (callback == null) {
      return;
    }

    _timer?.cancel();
    _timer = Timer(delay, callback);
  }

  /// Restarts the timer with [callback], replacing any previous one.
  void call(void Function() callback) {
    _callback = callback;
    _timer?.cancel();
    _timer = Timer(delay, callback);
  }

  /// Cancels a pending callback; the debouncer can still be triggered again.
  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}
