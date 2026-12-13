import 'package:analyzer/error/error.dart' show DiagnosticSeverity;
import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';
import 'package:starter_lints/src/starter_lint_rule.dart';

/// Forbids `BuildContext` as a stored field: it is bound to one element and goes stale after rebuilds or unmounts.
/// Pass it as a parameter to the methods that need it instead.
class AvoidBuildContextField extends StarterLintRule {
  const AvoidBuildContextField() : super(code: _code);

  static const _code = LintCode(
    name: 'avoid_build_context_field',
    problemMessage: 'Do not store BuildContext as a field.',
    correctionMessage:
        'Pass BuildContext as a parameter to the methods that need it.',
    errorSeverity: DiagnosticSeverity.WARNING,
  );

  @override
  void runRule(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    context.registry.addFieldDeclaration((node) {
      final type = node.fields.type;

      if (type == null) {
        return;
      }

      final typeName = type.toSource();

      if (typeName == 'BuildContext' || typeName == 'BuildContext?') {
        reporter.atNode(node, _code);
      }
    });
  }
}
