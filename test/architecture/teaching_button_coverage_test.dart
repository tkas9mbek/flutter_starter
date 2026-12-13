import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';

import 'helpers/feature_scan.dart';
import 'helpers/shrink_only_allowlist.dart';

// Shells that only host other routes; their children carry the buttons.
const _allowlist = <String, String>{
  'application/shell/screen/authenticated_wrapper.dart': 'auth route wrapper',
  'application/shell/screen/root_screen.dart': 'bottom-tab shell',
};

final _teachingButtonScreen = RegExp(
  r'TeachingButton\(\s*screen:\s*TeachingScreen\.(\w+)',
);

/// Every routed screen explains itself in dev builds.
Map<String, String> screensWithoutWhyButton(FeatureScan scan) => {
  for (final file in scan.files)
    if (file.inFolder('screen') &&
        file.code.contains('@RoutePage') &&
        !_teachingButtonScreen.hasMatch(file.code))
      file.path: '@RoutePage screen without a TeachingButton',
};

/// The [TeachingScreen] names some `TeachingButton(screen: …)` in [sources] uses.
Set<String> screensWithButton(Iterable<String> sources) => {
  for (final source in sources)
    for (final match in _teachingButtonScreen.allMatches(source))
      match.group(1)!,
};

Iterable<String> _libSources() => Directory('lib')
    .listSync(recursive: true)
    .whereType<File>()
    .where((file) => file.path.endsWith('.dart'))
    .map((file) => file.readAsStringSync());

void main() {
  expectShrinkOnly(
    rule: 'every @RoutePage screen has a Why button',
    violations: () => screensWithoutWhyButton(FeatureScan.fromDisk()),
    allowlist: _allowlist,
  );

  test('every TeachingScreen value has a Why button on some screen', () {
    final used = screensWithButton(_libSources());

    expect(
      TeachingScreen.values
          .map((screen) => screen.name)
          .where((name) => !used.contains(name)),
      isEmpty,
    );
  });

  group('the rule', () {
    Map<String, String> scan(String path, String source) =>
        screensWithoutWhyButton(FeatureScan({path: source}));

    test(
      'reports a routed screen without the button',
      () => expect(
        scan('a/ui/list/screen/a_screen.dart', '@RoutePage()\nclass A {}').keys,
        ['a/ui/list/screen/a_screen.dart'],
      ),
    );

    test(
      'accepts a routed screen with the button',
      () => expect(
        scan(
          'a/ui/list/screen/a_screen.dart',
          '@RoutePage()\nclass A { final b = '
              'TeachingButton(screen: TeachingScreen.a); }',
        ),
        isEmpty,
      ),
    );

    test(
      'ignores a button that is only mentioned in a comment',
      () => expect(
        scan(
          'a/ui/list/screen/a_screen.dart',
          '@RoutePage()\n// TeachingButton(screen: TeachingScreen.a)\nclass A {}',
        ).keys,
        ['a/ui/list/screen/a_screen.dart'],
      ),
    );

    test(
      'ignores files outside screen/',
      () => expect(
        scan('a/ui/list/widget/a_tile.dart', '@RoutePage()\nclass A {}'),
        isEmpty,
      ),
    );

    test(
      'reads the screen name from a wrapped call',
      () => expect(
        screensWithButton([
          'TeachingButton(\n  screen: TeachingScreen.calendar,\n)',
        ]),
        {'calendar'},
      ),
    );
  });
}
