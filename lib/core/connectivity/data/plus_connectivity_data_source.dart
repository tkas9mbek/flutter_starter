import 'dart:developer';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:starter/core/connectivity/domain/connectivity_data_source.dart';

class PlusConnectivityDataSource implements ConnectivityDataSource {
  const PlusConnectivityDataSource(this._connectivity);

  final Connectivity _connectivity;

  // onConnectivityChanged does not replay the current state on every platform, so it is read once first.
  @override
  Stream<bool> get onlineChanges async* {
    try {
      yield _hasTransport(await _connectivity.checkConnectivity());
    } on Object catch (error) {
      // A failed first check must not end the stream: later changes still clear the offline banner.
      log('Initial connectivity check failed: $error', name: 'Connectivity');
    }

    yield* _connectivity.onConnectivityChanged.map(_hasTransport);
  }

  static bool _hasTransport(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);
}
