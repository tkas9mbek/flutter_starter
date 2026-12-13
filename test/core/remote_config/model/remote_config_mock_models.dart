import 'package:starter/core/remote_config/model/remote_general_settings.dart';

import '../../../support/fixtures.dart';

class RemoteConfigMockModels {
  static final Map<String, dynamic> _rawGeneralSettings = sharedFixtureMap(
    'remote_general_settings.json',
  );

  static final RemoteGeneralSettings _generalSettings =
      RemoteGeneralSettings.fromJson(_rawGeneralSettings);

  static Map<String, dynamic> get rawGeneralSettings =>
      Map<String, dynamic>.from(_rawGeneralSettings);

  static RemoteGeneralSettings get generalSettings => _generalSettings;
}
