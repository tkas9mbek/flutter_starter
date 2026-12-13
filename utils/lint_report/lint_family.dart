// In the order the report prints them.
enum LintFamily {
  starter('starter lints', 'STARTER', 'custom_lint'),

  flutter('flutter lints', 'FLUTTER', 'flutter analyze');

  const LintFamily(this.heading, this.label, this.command);

  final String heading;

  // The name on the totals line.
  final String label;

  final String command;
}
