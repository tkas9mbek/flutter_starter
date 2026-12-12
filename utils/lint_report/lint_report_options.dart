import 'dart:io';

import 'lint_family.dart';
import 'lint_issue.dart';
import 'lint_level.dart';

const _summaryFlag = '--summary';

const _valuedOptions = {
  '--only',
  '--level',
  '--rule',
  '--path',
  '--starter-input',
  '--flutter-input',
};

/// The command-line filters of `lint_report`; [LintReportOptions.parse]
/// throws a [FormatException] on a bad argument.
final class LintReportOptions {
  const LintReportOptions({
    this.families = LintFamily.values,
    this.levels = LintLevel.values,
    this.summary = false,
    this.inputs = const {},
    this.rule,
    this.path,
  });

  /// Takes `--name value` and `--name=value`; `--level` may repeat.
  factory LintReportOptions.parse(List<String> args) {
    final values = _values(args);
    final only = values['--only']?.last;
    final levels = values['--level'] ?? [];
    final inputs = {
      for (final family in LintFamily.values)
        if (values['--${family.name}-input']?.last case final input?)
          family: input,
    };

    _check('--only', only == null ? [] : [only], LintFamily.values);
    _check('--level', levels, LintLevel.values);

    for (final input in inputs.values) {
      if (!File(input).existsSync()) {
        throw FormatException('No file $input.');
      }
    }

    return LintReportOptions(
      families: LintFamily.values
          .where(
            (family) =>
                (only == null || only == family.name) &&
                (inputs.isEmpty || inputs.containsKey(family)),
          )
          .toList(),
      levels: levels.isEmpty
          ? LintLevel.values
          : LintLevel.values.where((l) => levels.contains(l.name)).toList(),
      rule: values['--rule']?.last,
      path: values['--path']?.last,
      summary: values.containsKey(_summaryFlag),
      inputs: inputs,
    );
  }

  /// The families to run and print; with any `--<family>-input`, only the
  /// families given an input.
  final List<LintFamily> families;

  /// The levels to print, in [LintLevel] order whatever the flag order.
  final List<LintLevel> levels;
  final String? rule;

  /// A substring of the repo-relative file path.
  final String? path;

  /// Only the `rule (count)` lines.
  final bool summary;

  /// Saved outputs read instead of running the lints.
  final Map<LintFamily, String> inputs;

  bool accepts(LintIssue issue) =>
      levels.contains(issue.level) &&
      (rule == null || issue.rule == rule) &&
      issue.path.contains(path ?? '');
}

/// Each option's values in the order given; [_summaryFlag] takes none.
Map<String, List<String>> _values(List<String> args) {
  final values = <String, List<String>>{};
  final rest = args.iterator;

  while (rest.moveNext()) {
    final arg = rest.current;
    final (name, inline) = switch (arg.indexOf('=')) {
      -1 => (arg, null),
      final at => (arg.substring(0, at), arg.substring(at + 1)),
    };

    if (name == _summaryFlag && inline == null) {
      values[name] = [];
      continue;
    }

    if (!_valuedOptions.contains(name)) {
      throw FormatException('Unexpected argument $arg.');
    }

    final value = inline ?? (rest.moveNext() ? rest.current : null);

    if (value == null) {
      throw FormatException('$name takes a value.');
    }

    (values[name] ??= []).add(value);
  }

  return values;
}

void _check(String name, List<String> given, List<Enum> allowed) {
  final names = allowed.map((value) => value.name);

  for (final value in given) {
    if (!names.contains(value)) {
      throw FormatException('$name takes ${names.join('|')}, not $value.');
    }
  }
}
