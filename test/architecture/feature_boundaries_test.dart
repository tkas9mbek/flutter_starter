import 'package:flutter_test/flutter_test.dart';

import 'helpers/feature_scan.dart';
import 'helpers/shrink_only_allowlist.dart';

const _allowlist = {
  'application/application.dart → auth/ui/session/bloc/auth_bloc.dart':
      'the app shell provides the app-wide auth bloc above MaterialApp',
  'application/shell/widget/global_route_wrapper.dart → auth/ui/session/bloc/auth_bloc.dart':
      'the shell replaces the route stack when the auth status changes',
  'application/shell/screen/authenticated_wrapper.dart → auth/ui/session/bloc/auth_bloc.dart':
      'logout stays reachable when the signed-in user fails to load',
  'application/shell/screen/authenticated_wrapper.dart → account/ui/profile/bloc/user_bloc.dart':
      'the authenticated shell provides the signed-in user to every tab',
  'application/shell/screen/authenticated_wrapper.dart → account/ui/profile/widget/user_provider.dart':
      'the authenticated shell exposes the loaded user to every tab',
  'account/ui/profile/screen/profile_screen.dart → auth/ui/session/bloc/auth_bloc.dart':
      'the logout row dispatches to the app-wide auth bloc',
};

/// A feature reaches another one through its domain/ and model/, never its data/ or ui/.
Map<String, String> crossFeatureImports(FeatureScan scan) => {
  for (final (:importer, :imported) in scan.importEdges)
    if (imported.split('/').first != importer.feature &&
        (isInFolder(imported, 'data') || isInFolder(imported, 'ui')))
      '${importer.path} → $imported': 'reaches into another feature',
};

void main() {
  expectShrinkOnly(
    rule: "no feature imports another feature's data/ or ui/",
    violations: () => crossFeatureImports(FeatureScan.fromDisk()),
    allowlist: _allowlist,
  );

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
