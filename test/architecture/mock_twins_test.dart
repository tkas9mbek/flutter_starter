import 'package:flutter_test/flutter_test.dart';

import 'helpers/feature_scan.dart';
import 'helpers/shrink_only_allowlist.dart';

const _allowlist = <String, String>{};

final _apiDataSource = RegExp(r'^Api(\w+DataSource)$');

/// Every `Api*DataSource` needs a `Mock*` twin in its feature's data/mock/, or the mock build hits the backend.
Map<String, String> apiDataSourcesWithoutTwin(FeatureScan scan) {
  final twins = {
    for (final file in scan.files)
      if (file.path.contains('/data/mock/'))
        for (final header in file.classes) '${file.feature}:${header.name}',
  };

  return {
    for (final file in scan.files)
      for (final header in file.classes)
        if (_apiDataSource.firstMatch(header.name) case final match?
            when !twins.contains('${file.feature}:Mock${match[1]}'))
          header.name: file.path,
  };
}

void main() {
  expectShrinkOnly(
    rule: 'every Api*DataSource has a Mock* twin',
    violations: () => apiDataSourcesWithoutTwin(FeatureScan.fromDisk()),
    allowlist: _allowlist,
  );

  group('the rule', () {
    const api = {
      'a/data/api_a_data_source.dart':
          'class ApiADataSource implements ADataSource {}',
    };
    const twin = 'class MockADataSource implements ADataSource {}';

    test("accepts a twin in the feature's data/mock/", () {
      final scan = FeatureScan({
        ...api,
        'a/data/mock/mock_a_data_source.dart': twin,
      });

      expect(apiDataSourcesWithoutTwin(scan), isEmpty);
    });

    test(
      'reports a data source without a twin',
      () => expect(apiDataSourcesWithoutTwin(FeatureScan(api)), {
        'ApiADataSource': 'a/data/api_a_data_source.dart',
      }),
    );

    test('reports a twin outside data/mock/', () {
      final scan = FeatureScan({
        ...api,
        'a/data/mock_a_data_source.dart': twin,
      });

      expect(apiDataSourcesWithoutTwin(scan), hasLength(1));
    });

    test('reports a twin in another feature', () {
      final scan = FeatureScan({
        ...api,
        'b/data/mock/mock_a_data_source.dart': twin,
      });

      expect(apiDataSourcesWithoutTwin(scan), hasLength(1));
    });
  });
}
