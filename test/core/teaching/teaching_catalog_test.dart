import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:starter/core/teaching/model/teaching.dart';
import 'package:starter/core/teaching/model/teaching_catalog.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/model/teaching_topic.dart';

import 'helpers/teaching_integrity.dart';

const _madeUp = Teaching(
  id: 'made-up',
  pattern: 'Made up',
  summary: 'Points at nothing.',
  topic: TeachingTopic.branching,
  ruleIds: ['POLY-1', 'ZZ-99'],
  sources: ['lib/core/di/app_module.dart', 'lib/made/up.dart'],
  screens: {TeachingScreen.patterns},
);

void main() {
  group('TeachingCatalog.all', () {
    test(
      'every source path exists',
      () => expect(
        missingSources(TeachingCatalog.all, (path) => File(path).existsSync()),
        isEmpty,
      ),
    );

    test(
      'every rule ID is defined in docs/ai-context or AGENTS.md',
      () => expect(
        unknownRuleIds(TeachingCatalog.all, readDefinedRuleIds()),
        isEmpty,
      ),
    );

    test(
      'ids are unique',
      () => expect(duplicateIds(TeachingCatalog.all), isEmpty),
    );

    test('every entry has a rule ID and a source', () {
      for (final teaching in TeachingCatalog.all) {
        expect(teaching.ruleIds, isNotEmpty, reason: teaching.id);
        expect(teaching.sources, isNotEmpty, reason: teaching.id);
      }
    });
  });

  group('the checker', () {
    test(
      'reports a made-up path',
      () => expect(
        missingSources([_madeUp], (path) => File(path).existsSync()),
        ['made-up: lib/made/up.dart'],
      ),
    );

    test(
      'reports a made-up rule ID',
      () => expect(unknownRuleIds([_madeUp], readDefinedRuleIds()), [
        'made-up: ZZ-99',
      ]),
    );

    test(
      'reports a repeated id',
      () => expect(duplicateIds([_madeUp, _madeUp]), ['made-up']),
    );

    test(
      'reads IDs from table rows only',
      () => expect(
        definedRuleIds(['| A1 | rule |\n| `T4b` | rule |\nsee A2 in prose']),
        {'A1', 'T4b'},
      ),
    );
  });

  group('TeachingCatalog.forScreen', () {
    for (final screen in TeachingScreen.values) {
      test('$screen has at least one teaching', () {
        final teachings = TeachingCatalog.forScreen(screen);

        expect(teachings, isNotEmpty);
        expect(
          teachings.every((teaching) => teaching.screens.contains(screen)),
          isTrue,
        );
      });
    }
  });
}
