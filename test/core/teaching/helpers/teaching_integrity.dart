import 'dart:io';

import 'package:starter/core/teaching/model/teaching.dart';

/// A rule ID is defined where it opens a Markdown table row: `| POLY-7 | …`.
final _ruleIdRow = RegExp(
  r'^\|\s*`?([A-Z]+-?\d+[a-z]?)`?\s*\|',
  multiLine: true,
);

Set<String> definedRuleIds(Iterable<String> markdowns) => {
  for (final markdown in markdowns)
    for (final match in _ruleIdRow.allMatches(markdown)) match.group(1)!,
};

/// Rule IDs from `docs/ai-context/*.md` and `AGENTS.md` of the package the tests run in.
Set<String> readDefinedRuleIds() => definedRuleIds([
  ...Directory('docs/ai-context')
      .listSync()
      .whereType<File>()
      .where((file) => file.path.endsWith('.md'))
      .map((file) => file.readAsStringSync()),
  File('AGENTS.md').readAsStringSync(),
]);

List<String> missingSources(
  Iterable<Teaching> teachings,
  bool Function(String path) exists,
) => teachings
    .expand(
      (teaching) => teaching.sources
          .where((path) => !exists(path))
          .map((path) => '${teaching.id}: $path'),
    )
    .toList();

List<String> unknownRuleIds(
  Iterable<Teaching> teachings,
  Set<String> defined,
) => teachings
    .expand(
      (teaching) => teaching.ruleIds
          .where((ruleId) => !defined.contains(ruleId))
          .map((ruleId) => '${teaching.id}: $ruleId'),
    )
    .toList();

List<String> duplicateIds(Iterable<Teaching> teachings) {
  final seen = <String>{};

  return teachings
      .map((teaching) => teaching.id)
      .where((id) => !seen.add(id))
      .toList();
}
