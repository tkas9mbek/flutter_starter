import 'package:flutter_test/flutter_test.dart';

import 'helpers/feature_scan.dart';

void main() {
  group('FeatureFile', () {
    test('resolves package and relative imports to feature paths', () {
      final file = FeatureFile('a/ui/list/screen/a_screen.dart', '''
import 'package:flutter/material.dart';
import 'package:starter/features/b/data/b_source.dart';
import '../widget/a_tile.dart';
''');

      expect(file.imports, [
        'b/data/b_source.dart',
        'a/ui/list/widget/a_tile.dart',
      ]);
    });

    test('ignores imports inside comments and strings', () {
      final file = FeatureFile('a/data/a_source.dart', '''
// import 'package:starter/features/b/data/one.dart';
/* import 'package:starter/features/b/data/two.dart'; */
const example = "import 'package:starter/features/b/data/three.dart';";
''');

      expect(file.imports, isEmpty);
    });

    test('reads class headers that span several lines', () {
      final file = FeatureFile('a/ui/list/bloc/a_bloc.dart', '''
abstract class Base {}

class ACubit
    extends Cubit<int> with Refreshable implements Base {
  ACubit() : super(0);
}
''');

      expect(file.classes.map((header) => header.name), ['Base', 'ACubit']);
      expect(file.classes.last.extendsAny({'Bloc', 'Cubit'}), isTrue);
      expect(file.classes.first.extendsAny({'Bloc', 'Cubit'}), isFalse);
    });

    test('knows its feature and folders', () {
      final file = FeatureFile('a/data/mock/mock_a_source.dart', '');

      expect(file.feature, 'a');
      expect(file.inFolder('mock'), isTrue);
      expect(file.inFolder('ui'), isFalse);
    });
  });

  test('FeatureScan skips generated files', () {
    final scan = FeatureScan({
      'a/model/a.dart': 'class A {}',
      'a/model/a.freezed.dart': 'class _A {}',
      'a/model/a.g.dart': 'class _B {}',
    });

    expect(scan.files.map((file) => file.path), ['a/model/a.dart']);
  });
}
