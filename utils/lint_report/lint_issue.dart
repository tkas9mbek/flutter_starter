import 'lint_level.dart';

/// One diagnostic; [path] is relative to the repo root.
final class LintIssue {
  const LintIssue({
    required this.level,
    required this.rule,
    required this.path,
    required this.line,
    required this.column,
    required this.message,
  });

  final LintLevel level;
  final String rule;
  final String path;
  final int line;
  final int column;
  final String message;
}
