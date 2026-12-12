import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/error/error.dart' show DiagnosticSeverity;
import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';
import 'package:starter_lints/src/layer_paths.dart';
import 'package:starter_lints/src/starter_lint_rule.dart';

/// Suggests named parameters for functions, methods and constructors with 5+ positional parameters.
///
/// `@override` methods are skipped: their signature belongs to the supertype.
class PreferNamedParameters extends StarterLintRule {
  const PreferNamedParameters() : super(code: _code);

  static const _code = LintCode(
    name: 'prefer_named_parameters',
    problemMessage:
        'Use named parameters for functions with $_minPositionalParams+ parameters.',
    correctionMessage:
        'Convert the positional parameters to required named parameters.',
    errorSeverity: DiagnosticSeverity.INFO,
  );

  static const _minPositionalParams = 5;

  @override
  void runRule(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    if (isGeneratedOrTest(resolver.source.uri.path)) {
      return;
    }

    context.registry
      ..addFunctionDeclaration(
        (node) => _check(node.functionExpression.parameters, reporter),
      )
      ..addMethodDeclaration((node) {
        final hasOverride = node.metadata.any(
          (annotation) => annotation.name.name == 'override',
        );

        if (!hasOverride) {
          _check(node.parameters, reporter);
        }
      })
      ..addConstructorDeclaration((node) => _check(node.parameters, reporter));
  }

  void _check(FormalParameterList? parameters, DiagnosticReporter reporter) {
    final positionalCount =
        parameters?.parameters.where((param) => param.isPositional).length ?? 0;

    if (positionalCount >= _minPositionalParams) {
      reporter.atNode(parameters!, _code);
    }
  }
}
