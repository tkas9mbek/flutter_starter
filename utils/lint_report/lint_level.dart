/// custom_lint severities, in the order the report prints them.
enum LintLevel {
  error,
  warning,
  info;

  /// `ERROR`, `WARNING`, `INFO`: the spelling custom_lint uses.
  String get label => name.toUpperCase();

  static LintLevel? parse(String label) =>
      values.where((level) => level.label == label.toUpperCase()).firstOrNull;
}
