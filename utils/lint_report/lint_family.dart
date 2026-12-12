/// The two lint sources, in the order the report prints them.
enum LintFamily {
  /// The starter_lints rules, run by custom_lint.
  starter('starter lints', 'STARTER', 'custom_lint'),

  /// The analyzer and linter rules, run by `flutter analyze`.
  flutter('flutter lints', 'FLUTTER', 'flutter analyze');

  const LintFamily(this.heading, this.label, this.command);

  final String heading;

  /// The name on the totals line.
  final String label;

  /// The command that produces this family's issues.
  final String command;
}
