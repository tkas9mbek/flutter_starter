import 'dart:convert';

import 'lint_issue.dart';
import 'lint_level.dart';

/// `  lib/a.dart:12:3 • <message> • <rule> • ERROR`; the message itself may
/// contain ` • `.
final _customLintLine = RegExp(
  r'^\s*(\S.*?):(\d+):(\d+) • (.*) • (\S+) • (ERROR|WARNING|INFO)\s*$',
);

/// `   info • <message> • lib/a.dart:12:3 • <rule>`.
final _analyzerLine = RegExp(
  r'^\s*(error|warning|info) • (.*) • (\S+?):(\d+):(\d+) • (\S+)\s*$',
);

/// Reads the issues out of custom_lint output (its JSON or default text, e.g.
/// a saved CI log) and out of `flutter analyze` output.
abstract final class LintOutputParser {
  /// Saved custom_lint output: JSON when it holds a report, else text.
  static List<LintIssue> customLint(String output, {required String root}) =>
      json(output, root: root) ?? text(output);

  /// The issues of the JSON document in [output], or null when it holds
  /// none (custom_lint crashed or printed text).
  static List<LintIssue>? json(String output, {required String root}) {
    final start = output.indexOf(RegExp(r'^\{', multiLine: true));

    if (start < 0) {
      return null;
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(output.substring(start));
    } on FormatException {
      return null;
    }

    if (decoded case {'diagnostics': final List<Object?> diagnostics}) {
      return diagnostics
          .map((diagnostic) => _fromJson(diagnostic, root))
          .nonNulls
          .toList();
    }

    return null;
  }

  /// The issues of custom_lint's default text output.
  static List<LintIssue> text(String output) => LineSplitter.split(output)
      .map(_customLintLine.firstMatch)
      .nonNulls
      .map(
        (match) => LintIssue(
          level: LintLevel.parse(match[6]!)!,
          rule: match[5]!,
          path: match[1]!,
          line: int.parse(match[2]!),
          column: int.parse(match[3]!),
          message: _oneLine(match[4]!),
        ),
      )
      .toList();

  /// The issues of a `flutter analyze` run. The root and a workspace package
  /// can both analyze a file, so a repeated line counts once.
  static List<LintIssue> analyzer(String output) => LineSplitter.split(output)
      .toSet()
      .map(_analyzerLine.firstMatch)
      .nonNulls
      .map(
        (match) => LintIssue(
          level: LintLevel.parse(match[1]!)!,
          rule: match[6]!,
          path: match[3]!,
          line: int.parse(match[4]!),
          column: int.parse(match[5]!),
          message: _oneLine(match[2]!),
        ),
      )
      .toList();
}

LintIssue? _fromJson(Object? diagnostic, String root) {
  if (diagnostic case {
    'code': final String rule,
    'severity': final String severity,
    'problemMessage': final String message,
    'location': {
      'file': final String file,
      'range': {'start': {'line': final int line, 'column': final int column}},
    },
  }) {
    if (LintLevel.parse(severity) case final level?) {
      return LintIssue(
        level: level,
        rule: rule,
        path: file.startsWith('$root/')
            ? file.substring(root.length + 1)
            : file,
        line: line,
        column: column,
        message: _oneLine(message),
      );
    }
  }

  return null;
}

String _oneLine(String message) =>
    message.replaceAll(RegExp(r'\s+'), ' ').trim();
