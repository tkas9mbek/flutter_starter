import 'package:starter/core/connectivity/data/mock/mock_connectivity_scenarios.dart';
import 'package:starter/core/connectivity/domain/connectivity_data_source.dart';

/// Replays a scripted transport sequence instead of the device's own, so the
/// mock build never shows the banner unless a scenario asks for it.
class MockConnectivityDataSource implements ConnectivityDataSource {
  const MockConnectivityDataSource([
    this._script = MockConnectivityScenarios.alwaysOnline,
  ]);

  final List<bool> _script;

  @override
  Stream<bool> get onlineChanges => Stream.fromIterable(_script);
}
