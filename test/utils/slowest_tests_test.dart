import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../utils/slowest_tests.dart';

const _root = '/repo';

/// JSON-reporter events of one suite: a hidden `loading` pseudo-test, then
/// [tests] as `name → ms`, run one after another.
List<String> _events(Map<String, int> tests, {int loadMs = 2000}) {
  var time = 0;
  var id = 1;
  final lines = <String>[
    jsonEncode({
      'type': 'suite',
      'suite': {'id': 0, 'path': '$_root/test/a_test.dart'},
      'time': 0,
    }),
  ];
  void timed(String name, int ms, {bool hidden = false}) {
    lines
      ..add(
        jsonEncode({
          'type': 'testStart',
          'test': {'id': id, 'name': name, 'suiteID': 0},
          'time': time,
        }),
      )
      ..add(
        jsonEncode({
          'type': 'testDone',
          'testID': id,
          'hidden': hidden,
          'time': time + ms,
        }),
      );
    time += ms;
    id++;
  }

  timed('loading $_root/test/a_test.dart', loadMs, hidden: true);
  tests.forEach(timed);

  return lines;
}

void main() {
  group('SlowestTestsReport', () {
    test('lists the slowest tests first and honours top', () {
      final report = SlowestTestsReport.parse(
        _events({'fast': 100, 'slowest': 3000, 'middle': 1500}),
        root: _root,
      );

      final text = report.render(top: 2, files: 5);

      expect(text, contains('3.0 s  test/a_test.dart  ::  slowest'));
      expect(text.indexOf('slowest'), lessThan(text.indexOf('middle')));
      expect(text, isNot(contains('fast')));
    });

    test('counts the hidden loading entry as a file load, not a test', () {
      final report = SlowestTestsReport.parse(
        _events({'only': 50}, loadMs: 2500),
        root: _root,
      );

      expect(report.tests.map((test) => test.name), ['only']);
      expect(report.loads.single.file, 'test/a_test.dart');
      expect(report.loads.single.ms, 2500);
    });

    test('skips other hidden entries and lines that are not JSON', () {
      final lines = [
        'Observatory listening on …',
        ..._events({'setUpAll': 400, 'kept': 10}),
      ];
      final hiddenSetUp = lines.indexWhere(
        (line) => line.contains('"testDone"') && line.contains('"testID":2'),
      );
      lines[hiddenSetUp] = lines[hiddenSetUp].replaceFirst(
        '"hidden":false',
        '"hidden":true',
      );

      final report = SlowestTestsReport.parse(lines, root: _root);

      expect(report.tests.map((test) => test.name), ['kept']);
    });
  });

  group('runSlowestTests', () {
    late Directory temp;

    setUp(() => temp = Directory.systemTemp.createTempSync('slowest_tests'));

    tearDown(() => temp.deleteSync(recursive: true));

    test('prints the hint and exits 0 when there is no report', () {
      final out = StringBuffer();

      final code = runSlowestTests(['${temp.path}/missing.json'], out);

      expect(code, 0);
      expect(out.toString(), contains('No test report found'));
    });

    test('prints the hint and exits 0 for an empty report', () {
      final empty = File('${temp.path}/empty.json')..writeAsStringSync('');
      final out = StringBuffer();

      final code = runSlowestTests([empty.path], out);

      expect(code, 0);
      expect(out.toString(), contains('No test report found'));
    });

    test('reads --top from the arguments', () {
      final report = File('${temp.path}/report.json')
        ..writeAsStringSync(_events({'first': 900, 'second': 800}).join('\n'));
      final out = StringBuffer();

      final code = runSlowestTests(['--top=1', report.path], out);

      expect(code, 0);
      expect(out.toString(), contains('first'));
      expect(out.toString(), isNot(contains('second')));
    });
  });
}
