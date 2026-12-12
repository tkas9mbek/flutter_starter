import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:starter/core/connectivity/domain/connectivity_data_source.dart';

class PlusConnectivityDataSource implements ConnectivityDataSource {
  const PlusConnectivityDataSource(this._connectivity);

  final Connectivity _connectivity;

  // onConnectivityChanged does not replay the current state on every
  // platform, so it is read once before following the changes.
  @override
  Stream<bool> get onlineChanges async* {
    yield _hasTransport(await _connectivity.checkConnectivity());
    yield* _connectivity.onConnectivityChanged.map(_hasTransport);
  }

  static bool _hasTransport(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);
}
