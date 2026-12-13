import 'package:analyzer/error/error.dart' show DiagnosticSeverity;
import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';
import 'package:starter_lints/src/layer_paths.dart';
import 'package:starter_lints/src/starter_lint_rule.dart';

/// Detects naming anti-patterns: "Impl" suffix, "Module" in names,
/// "Model" suffix.
class AvoidNamingAntipatterns extends StarterLintRule {
  const AvoidNamingAntipatterns() : super(code: _implCode);

  static const _implCode = LintCode(
    name: 'avoid_naming_antipatterns',
    problemMessage: 'Avoid "Impl" suffix. Use concrete naming instead.',
    correctionMessage: 'Rename: TaskDataSourceImpl → ApiTaskDataSource.',
    errorSeverity: DiagnosticSeverity.WARNING,
  );

  static const _moduleCode = LintCode(
    name: 'avoid_naming_antipatterns',
    problemMessage: 'Avoid "Module" in class names.',
    correctionMessage: 'Rename: ModuleRepository → FeatureRepository.',
    errorSeverity: DiagnosticSeverity.WARNING,
  );

  static const _modelCode = LintCode(
    name: 'avoid_naming_antipatterns',
    problemMessage: 'Avoid "Model" suffix in data model classes.',
    correctionMessage: 'Rename: PaymentCategoryModel → PaymentCategory.',
    errorSeverity: DiagnosticSeverity.INFO,
  );

  @override
  void runRule(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    context.registry.addClassDeclaration((node) {
      final name = node.name.lexeme;

      if (name.endsWith('Impl')) {
        reporter.atNode(node, _implCode);
      }

      if (name.contains('Module')) {
        if (name.endsWith('Repository') ||
            name.endsWith('DataSource') ||
            name.endsWith('Bloc') ||
            name.endsWith('Service')) {
          reporter.atNode(node, _moduleCode);
        }
      }

      if (name.endsWith('Model') && !name.endsWith('UiModel')) {
        final folders = sourceFolders(resolver.source.uri.path) ?? const [];

        if (folders.contains('model') || folders.contains('models')) {
          reporter.atNode(node, _modelCode);
        }
      }
    });
  }
}
