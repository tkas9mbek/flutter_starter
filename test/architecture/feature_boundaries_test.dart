import 'package:flutter_test/flutter_test.dart';

import 'helpers/feature_scan.dart';
import 'helpers/shrink_only_allowlist.dart';

const _allowlist = {
  'auth/ui/register/screen/registration_screen.dart → application/environment/ui/switcher/widget/dev_mode_activator.dart':
      'dev-only tap target that opens the environment switcher it lives with',
  'auth/ui/login/screen/login_screen.dart → application/environment/ui/switcher/widget/dev_mode_activator.dart':
      'dev-only tap target that opens the environment switcher it lives with',
  'application/environment/ui/dev_menu/widget/dev_menu_language_section.dart → settings/ui/language/bloc/language_cubit.dart':
      'the dev menu changes the same app-wide language the Settings screen owns',
  'application/environment/ui/dev_menu/widget/dev_menu_theme_section.dart → settings/ui/theme/bloc/theme_cubit.dart':
      'the dev menu changes the same app-wide theme the Settings screen owns',
  'application/application.dart → settings/ui/language/bloc/language_cubit.dart':
      'the app shell provides the app-wide language cubit above MaterialApp',
  'application/application.dart → settings/ui/theme/bloc/theme_cubit.dart':
      'the app shell provides the app-wide theme cubit above MaterialApp',
  'application/root/screen/authenticated_wrapper.dart → profile/ui/overview/bloc/user_bloc.dart':
      'the authenticated shell provides the signed-in user to every tab',
  'application/global/widget/themed_material_app.dart → settings/ui/theme/helpers/theme_mode_helper.dart':
      'ThemeModeOption to ThemeMode mapping; candidate to move onto the model (S8)',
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
