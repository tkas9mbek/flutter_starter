import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart' show DiagnosticSeverity;
import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';
import 'package:starter_lints/src/layer_paths.dart';
import 'package:starter_lints/src/starter_lint_rule.dart';

/// Warns on a helper that returns a widget, a nullable widget or a list of widgets; an undeclared return type is
/// inferred from an arrow body. Any `_build*` is reported; under `lib/` so is any private method and any private or
/// local function, except a builder callback (first parameter `BuildContext`). Overrides and `external/` are skipped.
class AvoidWidgetFunctions extends StarterLintRule {
  const AvoidWidgetFunctions() : super(code: _code);

  static const _code = LintCode(
    name: 'avoid_widget_functions',
    problemMessage:
        'Avoid functions that return Widget. Extract to a widget class instead.',
    correctionMessage: 'Create a StatelessWidget or StatefulWidget class.',
    errorSeverity: DiagnosticSeverity.WARNING,
  );

  static const _widgetLists = {'List', 'Iterable'};

  @override
  void runRule(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    final folders = libFolders(resolver.source.uri.path);

    if (folders?.contains('external') ?? false) {
      return;
    }

    final inLib = folders != null;

    context.registry.addMethodDeclaration((node) {
      final name = node.name.lexeme;
      final isOverride = node.metadata.any(
        (annotation) => annotation.name.name == 'override',
      );
      final isHelper =
          name.startsWith('_build') || (inLib && name.startsWith('_'));

      if (!isOverride &&
          isHelper &&
          _returnsWidget(node.returnType, node.body)) {
        reporter.atNode(node, _code);
      }
    });

    context.registry.addFunctionDeclaration((node) {
      final name = node.name.lexeme;
      final function = node.functionExpression;
      final isLocal = node.parent is FunctionDeclarationStatement;
      final isHelper =
          name.startsWith('_build') ||
          (inLib &&
              (isLocal || name.startsWith('_')) &&
              !_isBuilderCallback(function.parameters));

      if (isHelper && _returnsWidget(node.returnType, function.body)) {
        reporter.atNode(node, _code);
      }
    });
  }

  // `(BuildContext context, …) => Widget` is handed to a builder parameter, not called to inline a subtree.
  bool _isBuilderCallback(FormalParameterList? parameters) {
    final first = parameters?.parameters.firstOrNull;

    return first?.declaredFragment?.element.type.element?.name ==
        'BuildContext';
  }

  bool _returnsWidget(TypeAnnotation? returnType, FunctionBody body) {
    var type = returnType?.type;

    if (returnType == null && body is ExpressionFunctionBody) {
      type = body.expression.staticType;
    }

    if (type is! InterfaceType) {
      return false;
    }

    if (_widgetLists.contains(type.element.name)) {
      return type.typeArguments.length == 1 &&
          _isWidget(type.typeArguments.first);
    }

    return _isWidget(type);
  }

  // Name-based so the rule also runs where Flutter is not resolvable (lint fixtures).
  bool _isWidget(DartType type) =>
      type is InterfaceType &&
      [
        type,
        ...type.allSupertypes,
      ].any((candidate) => candidate.element.name == 'Widget');
}
