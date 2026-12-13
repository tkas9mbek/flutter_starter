class CoreConsts {
  // Replace with your application store URLs before release.
  static const String appStoreUrl = 'https://apps.apple.com/app/id0000000000';
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.example.app';

  // Keep in sync with pubspec.yaml version.
  static const String appVersion = '3.3.0';

  // Placeholders: replace both before going live; a non-mock environment that still uses them is refused.
  static const String prodBaseUrl = 'https://api.example.com';
  static const String devBaseUrl = 'https://api.dev.example.com';
  static const String prodGeneralApiUrl = '$prodBaseUrl/api/v1';
  static const String devGeneralApiUrl = '$devBaseUrl/api/v1';

  static const int apiTimeoutSeconds = 30;
}
