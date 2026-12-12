import 'package:bloc/bloc.dart';
import 'package:flutter_test/flutter_test.dart';

/// Dispatches [event] twice while the first call (a `MockJsonApi.hold` or a device-seam completer) is held, then
/// lets it answer through [release].
Future<void> dispatchTwiceWhileHeld<E>(
  Bloc<E, Object?> bloc,
  E event,
  void Function() release,
) async {
  bloc.add(event);
  await pumpEventQueue();
  bloc.add(event);
  await pumpEventQueue();
  release();
  await pumpEventQueue();
}
