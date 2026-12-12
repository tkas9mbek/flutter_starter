/// Lint report: runs starter_lints (custom_lint) and `flutter analyze` over
/// the repo and prints each family's issues by level, then by rule:
/// `rule (count)` and the files it fires in.
///
/// Run from the repo root: `fvm dart run utils/lint_report.dart [options]`.
/// Options: `--only starter|flutter`, `--level error|warning|info`
/// (repeatable), `--rule <name>`, `--path <substring>`, `--summary` (counts
/// only), `--starter-input <file>` / `--flutter-input <file>` (a saved
/// custom_lint JSON or text / `flutter analyze` output instead of a run).
/// Exit codes: 0 no ERROR printed, 1 an ERROR printed, 2 a lint run printed
/// no report, 64 bad arguments.
library;

import 'dart:io';

import 'lint_report/lint_report_command.dart';

Future<void> main(List<String> args) async =>
    exit(await LintReportCommand(out: stdout, err: stderr).run(args));
