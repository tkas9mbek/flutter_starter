import 'package:starter/core/teaching/model/teaching.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/model/teaching_topic.dart';

const accountTeachings = <Teaching>[
  Teaching(
    id: 'settings-data-source-roles',
    pattern: 'Abstract data source in domain/',
    summary:
        'SettingsDataSource is the abstract type in domain/, and '
        'LocalSettingsDataSource implements it in data/. The '
        'repository_data_source_roles lint fails the build if they swap.',
    topic: TeachingTopic.composition,
    ruleIds: ['A1', 'A2', 'ARCH-3'],
    sources: [
      'lib/features/settings/domain/settings_data_source.dart',
      'lib/features/settings/data/local_settings_data_source.dart',
      'lib/features/settings/domain/settings_repository.dart',
      'packages/starter_lints/lib/src/lints/repository_data_source_roles.dart',
    ],
    screens: {TeachingScreen.settings},
  ),
  Teaching(
    id: 'mock-json-api',
    pattern: 'MockJsonApi in API data-source tests',
    summary:
        'The profile API test runs a real DioApiClient against canned JSON, '
        'so fromJson and toJson run for real. Each request is recorded with '
        'its method, path and wire body.',
    topic: TeachingTopic.testing,
    ruleIds: ['T4b', 'TEST-1'],
    sources: [
      'packages/starter_test_support/lib/mock_json_api.dart',
      'test/features/profile/data/api_profile_data_source_test.dart',
    ],
    screens: {TeachingScreen.profile},
  ),
];
