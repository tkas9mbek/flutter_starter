import 'dart:io';

import 'lint_family.dart';
import 'lint_issue.dart';
import 'lint_output_parser.dart';
import 'lint_report.dart';
import 'lint_report_options.dart';
import 'lint_runners.dart';

/// One lint run from the repo root: its exit code and stdout.
typedef LintRun = Future<(int, String)> Function();

const lintReportUsage =
    'usage: fvm dart run utils/lint_report.dart [--only starter|flutter] '
    '[--level error|warning|info]... [--rule <name>] [--path <substring>] '
    '[--summary] [--starter-input <saved custom_lint output>] '
    '[--flutter-input <saved flutter analyze output>]';

/// Runs custom_lint and `flutter analyze` (or reads saved outputs) and
/// prints each family's issues by level, then by rule.
final class LintReportCommand {
  LintReportCommand({
    required this.out,
    required this.err,
    this.runners = const {
      LintFamily.starter: runCustomLint,
      LintFamily.flutter: runFlutterAnalyze,
    },
    this.starterRules = readStarterRuleNames,
    String? root,
  }) : root = root ?? Directory.current.path;

  final StringSink out;
  final StringSink err;
  final Map<LintFamily, LintRun> runners;

  /// Dropped from the flutter family when the analyzer plugin reports them.
  final Set<String> Function() starterRules;

  /// Absolute custom_lint paths are printed relative to this folder.
  final String root;

  /// 0 no ERROR printed, 1 an ERROR printed, 2 a lint run printed no
  /// report, 64 bad arguments.
  Future<int> run(List<String> args) async {
    final LintReportOptions options;
    try {
      options = LintReportOptions.parse(args);
    } on FormatException catch (e) {
      err
        ..writeln(e.message)
        ..writeln(lintReportUsage);

      return 64;
    }

    if (options.inputs.isEmpty) {
      final commands = options.families.map((family) => family.command);
      out.writeln('Running ${commands.join(' and ')}: it takes a while...');
    }

    final reports = <LintFamily, LintReport>{};

    for (final family in options.families) {
      final issues = await _issues(family, options.inputs[family]);

      if (issues == null) {
        return 2;
      }

      reports[family] = LintReport(
        issues.where(options.accepts),
        levels: options.levels,
      );
    }

    _write(out, reports, summary: options.summary);

    return reports.values.any((report) => report.hasErrors) ? 1 : 0;
  }

  /// The family's issues, or null (after saying why) when its run printed
  /// no report.
  Future<List<LintIssue>?> _issues(LintFamily family, String? input) async {
    final (exitCode, output) = input != null
        ? (0, File(input).readAsStringSync())
        : await runners[family]!();
    final issues = _parse(
      family,
      output,
      exitCode: exitCode,
      saved: input != null,
      root: root,
    );

    if (issues == null) {
      err.writeln(
        '${family.heading}: the run exited with $exitCode and printed no '
        'report:\n$output',
      );
    }

    return switch (family) {
      LintFamily.flutter when issues != null => _withoutStarterRules(issues),
      _ => issues,
    };
  }

  List<LintIssue> _withoutStarterRules(List<LintIssue> issues) {
    final starter = starterRules();

    return issues.where((issue) => !starter.contains(issue.rule)).toList();
  }
}

/// Each family's section, two blank lines apart, then one totals line each.
void _write(
  StringSink out,
  Map<LintFamily, LintReport> reports, {
  required bool summary,
}) {
  final sections = reports.entries.map(
    (entry) =>
        '${entry.key.heading}:\n\n${entry.value.render(summary: summary)}',
  );
  out.write('${sections.join('\n\n\n')}\n\n');

  for (final MapEntry(key: family, value: report) in reports.entries) {
    out.writeln('${family.label.padRight(8)} ${report.totals}');
  }
}

/// A live custom_lint run prints JSON; a saved one may be its text output.
/// With --no-fatal-* flutter analyze exits 0 on infos and warnings and
/// non-zero on errors, which it prints, so a failed run without issues
/// printed no report.
List<LintIssue>? _parse(
  LintFamily family,
  String output, {
  required int exitCode,
  required bool saved,
  required String root,
}) => switch (family) {
  LintFamily.starter when saved => LintOutputParser.customLint(
    output,
    root: root,
  ),
  LintFamily.starter => LintOutputParser.json(output, root: root),
  LintFamily.flutter => switch (LintOutputParser.analyzer(output)) {
    final issues when issues.isEmpty && exitCode != 0 => null,
    final issues => issues,
  },
};
