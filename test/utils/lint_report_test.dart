import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../utils/lint_report/lint_family.dart';
import '../../utils/lint_report/lint_level.dart';
import '../../utils/lint_report/lint_output_parser.dart';
import '../../utils/lint_report/lint_report_command.dart';

const _root = '/repo';

String _diagnostic(String rule, String severity, String file, int line) =>
    '{"code":"$rule","severity":"$severity","type":"LINT",'
    '"location":{"file":"$_root/$file","range":{'
    '"start":{"offset":0,"line":$line,"column":1},'
    '"end":{"offset":9,"line":$line,"column":9}}},'
    '"problemMessage":"Message of $rule."}';

/// `dart run custom_lint --format json`, with the progress line it prints
/// before the document.
final _customLintJson =
    'Analyzing...\n{"version":1,"diagnostics":[${[_diagnostic('class_size_warning', 'INFO', 'lib/a/big.dart', 3), _diagnostic('class_size_warning', 'INFO', 'lib/b/big.dart', 5), _diagnostic('avoid_mutable_bloc_fields', 'ERROR', 'lib/c/c_bloc.dart', 7), _diagnostic('blank_line_before_return', 'INFO', 'lib/a/big.dart', 9)].join(',')}]}';

/// `flutter analyze`: one line printed twice (root and package both analyze
/// the file) and a starter_lints rule the analyzer plugin echoes.
const _analyzeText = '''
Analyzing repo...

   info • Use const • lib/a.dart:1:1 • prefer_const_constructors
   info • Use const • lib/a.dart:1:1 • prefer_const_constructors
warning • Unused • lib/b.dart:2:3 • unused_local_variable
   info • Too long • lib/a/big.dart:3:1 • class_size_warning

3 issues found.
''';

void main() {
  group('LintOutputParser', () {
    test('reads custom_lint JSON with repo-relative paths', () {
      final issues = LintOutputParser.json(_customLintJson, root: _root)!;

      expect(issues, hasLength(4));
      expect(issues[2].level, LintLevel.error);
      expect(issues[2].path, 'lib/c/c_bloc.dart');
      expect(issues[2].line, 7);
    });

    test('falls back to custom_lint text when there is no JSON', () {
      const text =
          '  lib/a.dart:4:2 • Split it • into two • class_size_warning • INFO';

      expect(LintOutputParser.json(text, root: _root), isNull);
      final issue = LintOutputParser.customLint(text, root: _root).single;
      expect(issue.message, 'Split it • into two');
      expect(issue.rule, 'class_size_warning');
    });

    test('counts a repeated analyzer line once', () {
      final issues = LintOutputParser.analyzer(_analyzeText);

      expect(issues.map((issue) => issue.rule), [
        'prefer_const_constructors',
        'unused_local_variable',
        'class_size_warning',
      ]);
    });
  });

  group('LintReportCommand', () {
    late Directory temp;
    late StringBuffer out;
    late StringBuffer err;
    late List<String> inputs;

    LintReportCommand command({Map<LintFamily, LintRun> runners = const {}}) =>
        LintReportCommand(
          out: out,
          err: err,
          root: _root,
          runners: runners,
          starterRules: () => {'class_size_warning'},
        );

    setUp(() {
      temp = Directory.systemTemp.createTempSync('lint_report');
      out = StringBuffer();
      err = StringBuffer();
      final starter = File('${temp.path}/custom_lint.json')
        ..writeAsStringSync(_customLintJson);
      final flutter = File('${temp.path}/analyze.txt')
        ..writeAsStringSync(_analyzeText);
      inputs = [
        '--starter-input',
        starter.path,
        '--flutter-input=${flutter.path}',
      ];
    });

    tearDown(() => temp.deleteSync(recursive: true));

    test('groups saved outputs by family, then level, then rule', () async {
      final code = await command().run(inputs);

      final text = out.toString();
      final order = [
        'starter lints:',
        'error:',
        'avoid_mutable_bloc_fields (1)',
        'info:',
        'class_size_warning (2)',
        'a/big.dart, b/big.dart',
        'blank_line_before_return (1)',
        'flutter lints:',
        'unused_local_variable (1)',
        'prefer_const_constructors (1)',
        'STARTER  ERROR 1  WARNING 0  INFO 3',
        'FLUTTER  ERROR 0  WARNING 1  INFO 1',
      ].map(text.indexOf).toList();
      expect(order, everyElement(greaterThanOrEqualTo(0)));
      expect(order, orderedEquals([...order]..sort()));
      expect(
        text.substring(text.indexOf('flutter lints:')),
        isNot(contains('class_size_warning')),
      );
      expect(code, 1);
    });

    test('--level error prints only errors and still exits 1', () async {
      final code = await command().run([...inputs, '--level', 'error']);

      expect(out.toString(), contains('avoid_mutable_bloc_fields (1)'));
      expect(out.toString(), isNot(contains('info:')));
      expect(out.toString(), isNot(contains('blank_line_before_return')));
      expect(code, 1);
    });

    test('exits 0 when no ERROR is printed', () async {
      final code = await command().run([...inputs, '--level=info']);

      expect(out.toString(), contains('class_size_warning (2)'));
      expect(code, 0);
    });

    test('--rule, --path and --summary narrow the report', () async {
      final code = await command().run([
        ...inputs,
        '--only=starter',
        '--rule=class_size_warning',
        '--path=lib/a/',
        '--summary',
      ]);

      final text = out.toString();
      expect(text, contains('class_size_warning (1)'));
      expect(text, isNot(contains('big.dart')));
      expect(text, isNot(contains('flutter lints:')));
      expect(code, 0);
    });

    test('exits 2 when custom_lint printed no report', () async {
      final code = await command(
        runners: {
          LintFamily.starter: () async => (1, 'Bad state: plugin crashed'),
          LintFamily.flutter: () async => (0, ''),
        },
      ).run([]);

      expect(code, 2);
      expect(err.toString(), contains('plugin crashed'));
    });

    test('exits 2 when flutter analyze failed without issues', () async {
      final code = await command(
        runners: {LintFamily.flutter: () async => (3, 'Oops')},
      ).run(['--only', 'flutter']);

      expect(code, 2);
    });

    test('exits 64 on a bad argument', () async {
      expect(await command().run(['--only=eslint']), 64);
      expect(await command().run(['--unknown']), 64);
      expect(await command().run(['--starter-input=/no/such/file']), 64);
    });
  });
}
