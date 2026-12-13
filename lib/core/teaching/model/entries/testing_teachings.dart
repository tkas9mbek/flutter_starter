import 'package:starter/core/teaching/model/teaching.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/model/teaching_topic.dart';

const testingTeachings = <Teaching>[
  Teaching(
    id: 'architecture-specs',
    pattern: 'Shrink-only architecture specs',
    summary:
        'Tests scan lib/features for cross-feature imports, ui/ reaching '
        'data/, bloc or repository dependencies and API data sources without '
        'a twin. An allowlist may only shrink: a fixed entry left listed fails.',
    topic: TeachingTopic.testing,
    ruleIds: ['A3', 'A4', 'ARCH-5', 'M1'],
    sources: [
      'test/architecture/helpers/shrink_only_allowlist.dart',
      'test/architecture/helpers/feature_scan.dart',
      'test/architecture/ui_data_boundary_test.dart',
      'test/architecture/mock_twins_test.dart',
      'test/architecture/teaching_button_coverage_test.dart',
    ],
    screens: {TeachingScreen.patterns},
  ),
  Teaching(
    id: 'lint-fixtures',
    pattern: 'Lint fixtures and ignore-with-reason',
    summary:
        'A lint fixture folder holds a bad, a clean and an ignored case; the '
        'oldest lints have none yet. StarterLintRule honours '
        "'// ignore_for_file: rule — reason', which custom_lint alone drops.",
    topic: TeachingTopic.testing,
    ruleIds: ['FILE-2', 'ARCH-4', 'ARCH-5'],
    sources: [
      'packages/starter_lints/lib/src/starter_lint_rule.dart',
      'packages/starter_lints/lib/src/layer_paths.dart',
      'packages/starter_lints/lint_fixtures/lib/class_size_warning/ignored_with_reason.dart',
      'packages/starter_lints/lint_fixtures/analysis_options.yaml',
    ],
    screens: {},
  ),
  Teaching(
    id: 'test-support-helpers',
    pattern: 'Shared test helpers',
    summary:
        'starter_test_support holds settle (a fixed frame wait for endless '
        'loaders), FieldEditor (keyboard-like edits through formatters) and '
        'dispatchTwiceWhileHeld. The app and packages share one copy.',
    topic: TeachingTopic.testing,
    ruleIds: ['T7', 'BLOC-14'],
    sources: [
      'packages/starter_test_support/lib/settle.dart',
      'packages/starter_test_support/lib/field_editor.dart',
      'packages/starter_test_support/lib/dispatch_twice_while_held.dart',
    ],
    screens: {},
  ),
  Teaching(
    id: 'coverage-tooling',
    pattern: 'Logic coverage and slowest tests',
    summary:
        'coverage.sh adds a probe test that imports every lib file, so '
        'untested files count, and drops the globs in coverage_exclude.txt. '
        'slowest_tests.dart lists where the time of that run went.',
    topic: TeachingTopic.testing,
    ruleIds: ['T8'],
    sources: [
      'utils/testing/coverage.sh',
      'utils/testing/coverage_exclude.txt',
      'utils/testing/slowest_tests.dart',
    ],
    screens: {},
  ),
];
