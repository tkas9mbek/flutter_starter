import 'package:starter/core/connectivity/domain/connectivity_data_source.dart';

class ConnectivityRepository {
  const ConnectivityRepository(this._connectivityDataSource);

  final ConnectivityDataSource _connectivityDataSource;

  Stream<bool> get onlineChanges => _connectivityDataSource.onlineChanges;
}
