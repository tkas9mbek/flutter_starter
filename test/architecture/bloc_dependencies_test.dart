import 'package:flutter_test/flutter_test.dart';

import 'helpers/feature_scan.dart';
import 'helpers/shrink_only_allowlist.dart';

const _allowlist = <String, String>{};

bool _isBloc(ClassHeader header) => header.extendsAny({'Bloc', 'Cubit'});

/// A3: blocs never depend on other blocs; the UI coordinates them.
Map<String, String> blocDependencies(FeatureScan scan) => {
  for (final (:importer, :imported) in scan.importEdges)
    if (importer.declares(_isBloc) &&
        (scan.fileAt(imported)?.declares(_isBloc) ?? false))
      '${importer.path} → $imported': 'bloc imports a bloc',
};

void main() {
  expectShrinkOnly(
    rule: 'no bloc imports a bloc (A3)',
    violations: () => blocDependencies(FeatureScan.fromDisk()),
    allowlist: _allowlist,
  );

  group('the rule', () {
    const cubitB = {
      'b/ui/menu/bloc/b_cubit.dart': '''
class BCubit
    extends Cubit<int> {}
''',
    };
    const importCubitB =
        "import 'package:starter/features/b/ui/menu/bloc/b_cubit.dart';";

    Map<String, String> scan(String importer, String source) =>
        blocDependencies(FeatureScan({...cubitB, importer: source}));

    test(
      'reports a bloc importing a cubit',
      () => expect(
        scan(
          'a/ui/list/bloc/a_bloc.dart',
          '$importCubitB\nclass ABloc extends Bloc<AEvent, AState> {}',
        ).keys,
        ['a/ui/list/bloc/a_bloc.dart → b/ui/menu/bloc/b_cubit.dart'],
      ),
    );

    test(
      'allows a widget importing a cubit',
      () => expect(
        scan(
          'a/ui/list/screen/a_screen.dart',
          '$importCubitB\nclass AScreen extends StatelessWidget {}',
        ),
        isEmpty,
      ),
    );
  });
}
