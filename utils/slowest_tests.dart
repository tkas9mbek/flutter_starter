/// Slowest tests: where the time of a test run went, read from the JSON
/// report `flutter test --file-reporter json:<file>` writes.
///
/// Run from the repo root after `utils/coverage.sh` (or any run with that
/// reporter): `fvm dart run utils/slowest_tests.dart [--top=10] [--files=5]
/// [report.json ...]`. Without a path it reads build/test_report.json.
/// Always exits 0: it is a report, not a check.
library;

import 'dart:convert';
import 'dart:io';

const defaultReportPath = 'build/test_report.json';

const _defaultTop = 10;
const _defaultFiles = 5;

void main(List<String> args) => exitCode = runSlowestTests(args, stdout);

/// Prints the report of the reports named in [args] to [out]; returns 0.
int runSlowestTests(List<String> args, StringSink out) {
  final top = _option(args, 'top', _defaultTop);
  final files = _option(args, 'files', _defaultFiles);
  final given = args.where((arg) => !arg.startsWith('--')).toList();
  final paths = given.isEmpty ? [defaultReportPath] : given;
  final root = Directory.current.path;
  final reports = paths
      .map(File.new)
      .where((file) => file.existsSync())
      .map(
        (file) => SlowestTestsReport.parse(file.readAsLinesSync(), root: root),
      );
  final report = SlowestTestsReport.merge(reports);

  if (report.tests.isEmpty && report.loads.isEmpty) {
    out.writeln(
      'No test report found in ${paths.join(', ')}, so there is nothing to '
      'show. Run utils/coverage.sh, or `fvm flutter test '
      '--file-reporter json:$defaultReportPath`, first.',
    );

    return 0;
  }

  out.writeln(report.render(top: top, files: files));

  return 0;
}

/// One test, or one test file load, with its duration.
final class TimedTest {
  const TimedTest(this.file, this.name, this.ms);

  final String file;
  final String name;
  final int ms;
}

/// The tests and file loads of one or more runs, as the JSON reporter saw them.
final class SlowestTestsReport {
  const SlowestTestsReport({required this.tests, required this.loads});

  /// Pairs `testStart`/`testDone` events; the hidden `loading <file>`
  /// pseudo-test of each suite is its load time, other hidden entries
  /// (setUpAll, tearDownAll) are dropped. [root] is cut off file paths.
  factory SlowestTestsReport.parse(
    Iterable<String> lines, {
    required String root,
  }) {
    final tests = <TimedTest>[];
    final loads = <TimedTest>[];
    final suites = <int, String>{};
    final started = <int, (String, int, int?)>{};

    for (final line in lines) {
      switch (_decode(line)) {
        case {
          'type': 'suite',
          'suite': {'id': final int id, 'path': final String path},
        }:
          suites[id] = _relative(path, root);
        case {
          'type': 'testStart',
          'time': final int time,
          'test': {'id': final int id, 'name': final String name} && final test,
        }:
          started[id] = (name, time, test['suiteID'] as int?);
        case {
              'type': 'testDone',
              'testID': final int id,
              'time': final int time,
            } &&
            final event:
          if (started[id] case (final name, final from, final suiteId)) {
            if (name.startsWith('loading ')) {
              final file = _relative(name.substring('loading '.length), root);
              loads.add(TimedTest(file, name, time - from));
            } else if (event['hidden'] != true) {
              final file = suites[suiteId] ?? '?';
              tests.add(TimedTest(file, name, time - from));
            }
          }
      }
    }

    return SlowestTestsReport(tests: tests, loads: loads);
  }

  factory SlowestTestsReport.merge(Iterable<SlowestTestsReport> reports) =>
      SlowestTestsReport(
        tests: [for (final report in reports) ...report.tests],
        loads: [for (final report in reports) ...report.loads],
      );

  final List<TimedTest> tests;
  final List<TimedTest> loads;

  /// The [top] slowest tests, the [files] slowest file loads and a total.
  String render({required int top, required int files}) {
    final totalMs = tests.fold(0, (sum, test) => sum + test.ms);
    final total =
        '${tests.length} tests took ${_seconds(totalMs)} (summed over '
        'parallel workers, so it can exceed the run time).';

    return [
      'Slowest ${_count(top, tests.length)} tests:',
      ..._slowest(tests, top).map(
        (test) =>
            '  ${_seconds(test.ms).padLeft(7)}  ${test.file}  ::  ${test.name}',
      ),
      '',
      'Slowest ${_count(files, loads.length)} files to load:',
      ..._slowest(
        loads,
        files,
      ).map((load) => '  ${_seconds(load.ms).padLeft(7)}  ${load.file}'),
      '',
      total,
    ].join('\n');
  }
}

int _option(List<String> args, String name, int fallback) {
  final prefix = '--$name=';

  for (final arg in args) {
    if (arg.startsWith(prefix)) {
      return int.tryParse(arg.substring(prefix.length)) ?? fallback;
    }
  }

  return fallback;
}

Iterable<TimedTest> _slowest(List<TimedTest> timed, int count) =>
    ([...timed]..sort((a, b) => b.ms.compareTo(a.ms))).take(count);

String _count(int wanted, int available) =>
    wanted < available ? '$wanted of $available' : '$available';

String _seconds(int ms) => '${(ms / 1000).toStringAsFixed(1)} s';

String _relative(String path, String root) =>
    path.startsWith('$root/') ? path.substring(root.length + 1) : path;

Object? _decode(String line) {
  try {
    return jsonDecode(line);
  } on FormatException {
    return null;
  }
}
