import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:starter/core/connectivity/data/mock/mock_connectivity_data_source.dart';
import 'package:starter/core/connectivity/data/plus_connectivity_data_source.dart';
import 'package:starter/core/connectivity/domain/connectivity_data_source.dart';
import 'package:starter/core/connectivity/domain/connectivity_repository.dart';
import 'package:starter/core/di/app_module.dart';
import 'package:starter/core/di/mock_or_prod.dart';
import 'package:starter/core/global/global_variables.dart';

class ConnectivityModule extends AppModule {
  @override
  bool get requiresReconfiguration => true;

  @override
  List<Unregister> get unregisterCallbacks => [
    sl.unregisterIfRegistered<ConnectivityRepository>,
    sl.unregisterIfRegistered<ConnectivityDataSource>,
  ];

  @override
  void register() {
    sl
      ..registerSingleton<ConnectivityDataSource>(
        mockOrProd(
          mock: () => const MockConnectivityDataSource(),
          prod: () => PlusConnectivityDataSource(Connectivity()),
        ),
        lazy: true,
      )
      ..registerSingleton<ConnectivityRepository>(
        () => ConnectivityRepository(sl<ConnectivityDataSource>()),
        lazy: true,
      );
  }
}
