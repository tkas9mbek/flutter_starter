// ignore_for_file: match_file_name_to_class — one home for the key sets of both storages

class SharedPreferencesKeys {
  static const String languageCode = 'language_code';
  static const String themeMode = 'theme_mode';
  static const String launchedBefore = 'launched_before';
  // The stored value predates the rename; changing it would need a migration.
  static const String envName = 'env_url_key';
}

class SecureStorageKeys {
  static const String jwtTokenKey = 'jwt_token';
  static const String lastPushToken = 'last_push_token';
  static const String refreshToken = 'refresh_token';
}
