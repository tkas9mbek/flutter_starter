import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:starter/core/environment/domain/environment_data_source.dart';
import 'package:starter/core/global/storage_keys.dart';

class LocalEnvironmentDataSource implements EnvironmentDataSource {
  LocalEnvironmentDataSource(
    this._sharedPreferences,
    this._flutterSecureStorage,
  );

  final SharedPreferences _sharedPreferences;
  final FlutterSecureStorage _flutterSecureStorage;

  @override
  Future<void> saveEnvName(String name) async {
    await _sharedPreferences.setString(SharedPreferencesKeys.envName, name);
  }

  @override
  String? getEnvName() =>
      _sharedPreferences.getString(SharedPreferencesKeys.envName);

  @override
  Future<void> clearSecureStorage() async {
    await _flutterSecureStorage.deleteAll();
  }
}
