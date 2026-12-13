// From the repo root: `fvm dart run utils/lint_report.dart [options]`; see lint_report/lint_report_options.dart.
library;

import 'dart:io';

import 'lint_report/lint_report_command.dart';

Future<void> main(List<String> args) async =>
    exit(await LintReportCommand(out: stdout, err: stderr).run(args));
