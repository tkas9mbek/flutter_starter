import 'package:flutter_test/flutter_test.dart';

import 'helpers/feature_scan.dart';
import 'helpers/shrink_only_allowlist.dart';

const _allowlist = {
  'application/application.dart → auth/ui/session/bloc/auth_bloc.dart':
      'the app shell provides the app-wide auth bloc above MaterialApp',
  'application/shell/widget/global_route_wrapper.dart → auth/ui/session/bloc/auth_bloc.dart':
      'the shell replaces the route stack when the auth status changes',
  'application/shell/screen/authenticated_wrapper.dart → account/ui/profile/bloc/user_bloc.dart':
      'the authenticated shell loads the signed-in user once for every tab',
  'account/ui/profile/screen/profile_screen.dart → auth/ui/session/bloc/auth_bloc.dart':
      'the logout row dispatches to the app-wide auth bloc',
};

// A feature reaches another one through its domain/ and model/, never its data/ or ui/.
Map<String, String> crossFeatureImports(FeatureScan scan) => {
  for (final (:importer, :imported) in scan.importEdges)
    if (imported.split('/').first != importer.feature &&
        (isInFolder(imported, 'data') || isInFolder(imported, 'ui')))
      '${importer.path} → $imported': 'reaches into another feature',
};

// The direction table of docs/guides/structure.md; a feature missing here may depend on no other feature.
const _allowedDependencies = <String, Set<String>>{
  'application': {'account', 'auth'},
  'account': {'auth'},
};

// A feature imports only the features its row in _allowedDependencies names, so nothing imports `application`.
Map<String, String> featureDirectionViolations(FeatureScan scan) => {
  for (final (:importer, :imported) in scan.importEdges)
    if (imported.split('/').first case final target
        when target != importer.feature &&
            !(_allowedDependencies[importer.feature] ?? const {}).contains(
              target,
            ))
      '${importer.path} → $imported':
          '${importer.feature} may not depend on $target',
};

void main() {
  expectShrinkOnly(
    rule: "no feature imports another feature's data/ or ui/",
    violations: () => crossFeatureImports(FeatureScan.fromDisk()),
    allowlist: _allowlist,
  );

  expectShrinkOnly(
    rule: 'features depend only in the documented direction',
    violations: () => featureDirectionViolations(FeatureScan.fromDisk()),
    allowlist: const {},
  );

  group('the direction rule', () {
    Map<String, String> scan(String importer, String importedPath) =>
        featureDirectionViolations(
          FeatureScan({
            importer: "import 'package:starter/features/$importedPath';",
          }),
        );

    test(
      'allows a documented dependency',
      () => expect(
        scan('account/domain/a.dart', 'auth/domain/auth_repository.dart'),
        isEmpty,
      ),
    );

    test(
      "reports a dependency on another feature's domain/ outside the table",
      () => expect(
        scan('task/ui/list/screen/s.dart', 'note/domain/note_repository.dart'),
        hasLength(1),
      ),
    );

    test(
      'reports any import of application',
      () => expect(
        scan('auth/ui/login/screen/s.dart', 'application/shell/widget/w.dart'),
        hasLength(1),
      ),
    );
  });

  group('the rule', () {
    Map<String, String> scan(String importedPath) => crossFeatureImports(
      FeatureScan({
        'a/ui/list/screen/a_screen.dart':
            "import 'package:starter/features/$importedPath';",
      }),
    );

    test(
      "reports an import of another feature's ui/",
      () => expect(scan('b/ui/list/widget/b_tile.dart').keys, [
        'a/ui/list/screen/a_screen.dart → b/ui/list/widget/b_tile.dart',
      ]),
    );

    test(
      "reports an import of another feature's data/",
      () => expect(scan('b/data/api_b_data_source.dart'), hasLength(1)),
    );

    test("allows another feature's domain/ and model/", () {
      expect(scan('b/domain/b_repository.dart'), isEmpty);
      expect(scan('b/model/b.dart'), isEmpty);
    });

    test(
      "allows the feature's own ui/",
      () => expect(scan('a/ui/list/widget/a_tile.dart'), isEmpty),
    );
  });
}
