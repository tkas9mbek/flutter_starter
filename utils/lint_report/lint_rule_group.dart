import 'lint_issue.dart';

const _indent = '      ';

/// The width the file list wraps at.
const _width = 100;

/// The issues of one rule within one level.
final class LintRuleGroup {
  LintRuleGroup(this.rule, this.issues);

  final String rule;
  final List<LintIssue> issues;

  /// `rule (count)`, the group's first line.
  String get heading => '$rule (${issues.length})';

  /// The [heading], then the files the rule fires in, wrapped at [_width]:
  /// each file's shortest unique path suffix, `×n` when it fires n > 1 times.
  List<String> render() {
    final counts = <String, int>{};

    for (final issue in issues) {
      counts[issue.path] = (counts[issue.path] ?? 0) + 1;
    }

    final labels = _labels(counts.keys);
    final items =
        counts.entries
            .map(
              (entry) => entry.value > 1
                  ? '${labels[entry.key]} ×${entry.value}'
                  : labels[entry.key]!,
            )
            .toList()
          ..sort();

    return ['  $heading', ..._wrap(items)];
  }

  /// Most issues first, then by rule name, so the noisiest rule leads.
  static int byCountDescending(LintRuleGroup a, LintRuleGroup b) =>
      a.issues.length != b.issues.length
      ? b.issues.length.compareTo(a.issues.length)
      : a.rule.compareTo(b.rule);
}

/// [items] joined by `, ` over indented lines no wider than [_width], never
/// splitting an item.
List<String> _wrap(List<String> items) {
  final lines = <String>[];
  var line = '';

  for (final (index, item) in items.indexed) {
    final token = index < items.length - 1 ? '$item,' : item;

    if (line.isEmpty) {
      line = '$_indent$token';
    } else if (line.length + 1 + token.length <= _width) {
      line = '$line $token';
    } else {
      lines.add(line);
      line = '$_indent$token';
    }
  }

  return [
    ...lines,
    if (line.isNotEmpty) ...[line],
  ];
}

/// Every path's basename, grown by parent folders until no other path of
/// the group shows the same label.
Map<String, String> _labels(Iterable<String> paths) {
  final depths = {for (final path in paths) path: 1};
  String label(String path) {
    final parts = path.split('/');

    return parts.skip(parts.length - depths[path]!).join('/');
  }

  while (true) {
    final byLabel = <String, List<String>>{};

    for (final path in depths.keys) {
      (byLabel[label(path)] ??= []).add(path);
    }

    final clashing = byLabel.values
        .where((group) => group.length > 1)
        .expand((group) => group)
        .where((path) => depths[path]! < path.split('/').length)
        .toList();

    if (clashing.isEmpty) {
      return depths.map((path, _) => MapEntry(path, label(path)));
    }

    for (final path in clashing) {
      depths[path] = depths[path]! + 1;
    }
  }
}
