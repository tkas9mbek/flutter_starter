import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter/core/connectivity/domain/connectivity_data_source.dart';
import 'package:starter/core/connectivity/domain/connectivity_repository.dart';
import 'package:starter/core/connectivity/ui/banner/bloc/connectivity_cubit.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';

/// Lets the test push transport changes the way the platform would.
class _ControlledConnectivityDataSource implements ConnectivityDataSource {
  final _changes = StreamController<bool>.broadcast();

  bool get hasListener => _changes.hasListener;

  void publish({required bool isOnline}) => _changes.add(isOnline);

  void fail() => _changes.addError(const NoInternetException());

  Future<void> close() => _changes.close();

  @override
  Stream<bool> get onlineChanges => _changes.stream;
}

void main() {
  late _ControlledConnectivityDataSource dataSource;

  setUp(() => dataSource = _ControlledConnectivityDataSource());

  tearDown(() async => dataSource.close());

  ConnectivityCubit buildCubit() =>
      ConnectivityCubit(ConnectivityRepository(dataSource));

  test(
    'starts hidden',
    () => expect(buildCubit().state, const ConnectivityState.hidden()),
  );

  blocTest<ConnectivityCubit, ConnectivityState>(
    'stays hidden while online',
    build: buildCubit,
    act: (cubit) => dataSource.publish(isOnline: true),
    expect: () => const <ConnectivityState>[],
  );

  blocTest<ConnectivityCubit, ConnectivityState>(
    'going offline shows offline',
    build: buildCubit,
    act: (cubit) => dataSource.publish(isOnline: false),
    expect: () => const [ConnectivityState.offline()],
  );

  blocTest<ConnectivityCubit, ConnectivityState>(
    'coming back shows restored',
    build: buildCubit,
    act: (cubit) async {
      dataSource.publish(isOnline: false);
      await pumpEventQueue();
      dataSource.publish(isOnline: true);
    },
    expect: () => const [
      ConnectivityState.offline(),
      ConnectivityState.restored(),
    ],
  );

  blocTest<ConnectivityCubit, ConnectivityState>(
    'a stream error shows offline',
    build: buildCubit,
    act: (cubit) => dataSource.fail(),
    expect: () => const [ConnectivityState.offline()],
  );

  test(
    'restored hides after the display delay',
    () => fakeAsync((async) {
      final cubit = buildCubit();

      dataSource.publish(isOnline: false);
      async.flushMicrotasks();
      dataSource.publish(isOnline: true);
      async
        ..flushMicrotasks()
        ..elapse(
          ConnectivityCubit.restoredDisplayDuration -
              const Duration(milliseconds: 1),
        );

      expect(cubit.state, const ConnectivityState.restored());

      async.elapse(const Duration(milliseconds: 1));

      expect(cubit.state, const ConnectivityState.hidden());

      unawaited(cubit.close());
      async.flushMicrotasks();
    }),
  );

  test(
    'going offline again cancels the pending hide',
    () => fakeAsync((async) {
      final cubit = buildCubit();

      dataSource.publish(isOnline: false);
      async.flushMicrotasks();
      dataSource.publish(isOnline: true);
      async.flushMicrotasks();
      dataSource.publish(isOnline: false);
      async
        ..flushMicrotasks()
        ..elapse(ConnectivityCubit.restoredDisplayDuration * 2);

      expect(cubit.state, const ConnectivityState.offline());

      unawaited(cubit.close());
      async.flushMicrotasks();
    }),
  );

  test('close stops listening', () async {
    final cubit = buildCubit();
    expect(dataSource.hasListener, isTrue);

    await cubit.close();

    expect(dataSource.hasListener, isFalse);
  });
}
