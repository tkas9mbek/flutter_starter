import 'package:flutter_test/flutter_test.dart';
import 'package:starter/core/connectivity/data/mock/mock_connectivity_data_source.dart';
import 'package:starter/core/connectivity/data/mock/mock_connectivity_scenarios.dart';
import 'package:starter/core/connectivity/domain/connectivity_data_source.dart';
import 'package:starter/core/connectivity/domain/connectivity_repository.dart';
import 'package:starter/core/connectivity/ui/banner/bloc/connectivity_cubit.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';

class _ThrowingConnectivityDataSource implements ConnectivityDataSource {
  const _ThrowingConnectivityDataSource();

  @override
  Stream<bool> get onlineChanges => Stream.error(const NoInternetException());
}

void main() {
  ConnectivityCubit buildCubit(ConnectivityDataSource dataSource) {
    final cubit = ConnectivityCubit(ConnectivityRepository(dataSource));
    addTearDown(cubit.close);

    return cubit;
  }

  test('a dropped connection shows offline, then restored', () async {
    final cubit = buildCubit(
      const MockConnectivityDataSource(
        MockConnectivityScenarios.dropsAndRecovers,
      ),
    );

    await expectLater(
      cubit.stream,
      emitsInOrder(const [
        ConnectivityState.offline(),
        ConnectivityState.restored(),
      ]),
    );
  });

  test('a failing connectivity source leaves the banner offline', () async {
    final cubit = buildCubit(const _ThrowingConnectivityDataSource());

    await cubit.stream.first;

    expect(cubit.state, const ConnectivityState.offline());
  });
}
