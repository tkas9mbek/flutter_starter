import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:starter/core/connectivity/data/plus_connectivity_data_source.dart';

class _MockConnectivity extends Mock implements Connectivity {}

void main() {
  late _MockConnectivity connectivity;
  late StreamController<List<ConnectivityResult>> changes;

  setUp(() {
    connectivity = _MockConnectivity();
    changes = StreamController<List<ConnectivityResult>>();
    when(
      () => connectivity.onConnectivityChanged,
    ).thenAnswer((_) => changes.stream);
  });

  tearDown(() => changes.close());

  test('emits the first check, then every change', () async {
    when(
      () => connectivity.checkConnectivity(),
    ).thenAnswer((_) async => [ConnectivityResult.none]);

    final emitted = PlusConnectivityDataSource(
      connectivity,
    ).onlineChanges.take(2).toList();
    changes.add([ConnectivityResult.wifi]);

    expect(await emitted, [false, true]);
  });

  test('keeps following changes when the first check throws', () async {
    when(
      () => connectivity.checkConnectivity(),
    ).thenThrow(StateError('platform failure'));

    final emitted = PlusConnectivityDataSource(
      connectivity,
    ).onlineChanges.take(1).toList();
    changes.add([ConnectivityResult.mobile]);

    expect(await emitted, [true]);
  });
}
