import 'package:starter/features/account/data/mock/mock_profile_scenarios.dart';
import 'package:starter/features/account/domain/profile_data_source.dart';
import 'package:starter/features/account/model/user.dart';
import 'package:starter_toolkit/data/mock/mock_network_behavior.dart';

class MockProfileDataSource implements ProfileDataSource {
  const MockProfileDataSource(this._network);

  final MockNetworkBehavior _network;

  @override
  Future<User> getUserProfile() async {
    await _network.simulate();

    return MockProfileScenarios.user;
  }
}
