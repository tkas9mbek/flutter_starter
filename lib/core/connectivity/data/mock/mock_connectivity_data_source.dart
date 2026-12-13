import 'package:starter/core/connectivity/data/mock/mock_connectivity_scenarios.dart';
import 'package:starter/core/connectivity/domain/connectivity_data_source.dart';

// Replays a scripted transport sequence, so the mock build shows the banner only when a scenario asks for it.
class MockConnectivityDataSource implements ConnectivityDataSource {
  const MockConnectivityDataSource([
    this._script = MockConnectivityScenarios.alwaysOnline,
  ]);

  final List<bool> _script;

  @override
  Stream<bool> get onlineChanges => Stream.fromIterable(_script);
}
