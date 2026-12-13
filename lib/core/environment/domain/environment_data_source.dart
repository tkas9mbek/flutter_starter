abstract class EnvironmentDataSource {
  Future<void> saveEnvName(String name);

  Future<void> clearSecureStorage();

  String? getEnvName();
}
