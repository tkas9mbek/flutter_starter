import 'package:flutter_test/flutter_test.dart';

import 'helpers/feature_scan.dart';
import 'helpers/shrink_only_allowlist.dart';

const _allowlist = <String, String>{};

/// ui/ talks to a repository in domain/; data sources stay behind it.
Map<String, String> uiDataImports(FeatureScan scan) => {
  for (final (:importer, :imported) in scan.importEdges)
    if (importer.inFolder('ui') && isInFolder(imported, 'data'))
      '${importer.path} → $imported': 'ui/ bypasses the repository',
};

void main() {
  expectShrinkOnly(
    rule: 'no ui/ file imports data/',
    violations: () => uiDataImports(FeatureScan.fromDisk()),
    allowlist: _allowlist,
  );

  group('the rule', () {
    Map<String, String> scan(String importer, String importedPath) =>
        uiDataImports(
          FeatureScan({
            importer: "import 'package:starter/features/$importedPath';",
          }),
        );

    test(
      'reports a ui/ file importing data/',
      () => expect(
        scan(
          'a/ui/list/bloc/a_bloc.dart',
          'a/data/api_a_data_source.dart',
        ).keys,
        ['a/ui/list/bloc/a_bloc.dart → a/data/api_a_data_source.dart'],
      ),
    );

    test(
      'allows a ui/ file importing domain/',
      () => expect(
        scan('a/ui/list/bloc/a_bloc.dart', 'a/domain/a_repository.dart'),
        isEmpty,
      ),
    );

    test(
      'allows configs/ importing data/',
      () => expect(
        scan('a/configs/a_module.dart', 'a/data/api_a_data_source.dart'),
        isEmpty,
      ),
    );
  });
}
