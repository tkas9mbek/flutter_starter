import 'lint_issue.dart';
import 'lint_level.dart';
import 'lint_rule_group.dart';

/// Issues split by level (ERROR, WARNING, INFO), each level split by rule
/// with the noisiest rule first.
final class LintReport {
  LintReport(Iterable<LintIssue> issues, {this.levels = LintLevel.values})
    : _groups = {
        for (final level in levels)
          level: _byRule(issues.where((issue) => issue.level == level)),
      };

  /// The levels to print, in [LintLevel] order.
  final List<LintLevel> levels;
  final Map<LintLevel, List<LintRuleGroup>> _groups;

  /// True when the printed result holds an ERROR: the run exits with 1 then.
  bool get hasErrors => count(LintLevel.error) > 0;

  /// `ERROR n  WARNING n  INFO n` over the printed levels.
  String get totals =>
      levels.map((level) => '${level.label} ${count(level)}').join('  ');

  int count(LintLevel level) =>
      (_groups[level] ?? []).fold(0, (sum, group) => sum + group.issues.length);

  /// A `level:` section per level; with [summary], each rule's heading only.
  String render({bool summary = false}) => levels
      .map((level) => '${level.name}:\n\n${_body(_groups[level]!, summary)}')
      .join('\n\n');

  static String _body(List<LintRuleGroup> groups, bool summary) {
    if (groups.isEmpty) {
      return '  none';
    }

    if (summary) {
      return groups.map((group) => '  ${group.heading}').join('\n');
    }

    return groups.map((group) => group.render().join('\n')).join('\n\n');
  }

  static List<LintRuleGroup> _byRule(Iterable<LintIssue> issues) {
    final byRule = <String, List<LintIssue>>{};

    for (final issue in issues) {
      (byRule[issue.rule] ??= []).add(issue);
    }

    return byRule.entries
        .map((entry) => LintRuleGroup(entry.key, entry.value))
        .toList()
      ..sort(LintRuleGroup.byCountDescending);
  }
}
