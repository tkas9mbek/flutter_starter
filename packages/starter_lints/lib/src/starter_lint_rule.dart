import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';
import 'package:starter_lints/src/layer_paths.dart';

/// Base for every starter lint: honours `// ignore_for_file: <rule> — reason`, which custom_lint itself drops.
abstract class StarterLintRule extends DartLintRule {
  const StarterLintRule({required super.code});

  @override
  void run(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    if (isIgnoredForFile(resolver.source.contents.data, code.name)) {
      return;
    }

    runRule(resolver, reporter, context);
  }

  void runRule(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  );
}
