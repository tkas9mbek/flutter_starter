import 'package:flutter_test/flutter_test.dart';

import 'helpers/feature_scan.dart';
import 'helpers/shrink_only_allowlist.dart';

const _allowlist = <String, String>{};

bool _isRepository(ClassHeader header) => header.name.endsWith('Repository');

/// A4: repositories never depend on other repositories.
Map<String, String> repositoryDependencies(FeatureScan scan) => {
  for (final (:importer, :imported) in scan.importEdges)
    if (importer.declares(_isRepository) &&
        (scan.fileAt(imported)?.declares(_isRepository) ?? false))
      '${importer.path} → $imported': 'repository imports a repository',
};

void main() {
  expectShrinkOnly(
    rule: 'no repository imports a repository (A4)',
    violations: () => repositoryDependencies(FeatureScan.fromDisk()),
    allowlist: _allowlist,
  );

  group('the rule', () {
    const importRepositoryB =
        "import 'package:starter/features/b/domain/b_repository.dart';";

    Map<String, String> scan(String importer, String source) =>
        repositoryDependencies(
          FeatureScan({
            'b/domain/b_repository.dart': 'class BRepository {}',
            'b/domain/b_data_source.dart': 'abstract class BDataSource {}',
            importer: source,
          }),
        );

    test(
      'reports a repository importing another repository',
      () => expect(
        scan(
          'a/domain/a_repository.dart',
          '$importRepositoryB\nclass ARepository {}',
        ).keys,
        ['a/domain/a_repository.dart → b/domain/b_repository.dart'],
      ),
    );

    test(
      'allows a repository importing a data source',
      () => expect(
        scan(
          'a/domain/a_repository.dart',
          "import 'package:starter/features/b/domain/b_data_source.dart';\n"
              'class ARepository {}',
        ),
        isEmpty,
      ),
    );

    test(
      'allows a bloc importing a repository',
      () => expect(
        scan(
          'a/ui/list/bloc/a_bloc.dart',
          '$importRepositoryB\nclass ABloc extends Bloc<AEvent, AState> {}',
        ),
        isEmpty,
      ),
    );
  });
}
