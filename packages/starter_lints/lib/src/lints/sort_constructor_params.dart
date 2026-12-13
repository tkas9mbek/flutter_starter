import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/error/error.dart' show DiagnosticSeverity;
import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';
import 'package:starter_lints/src/starter_lint_rule.dart';

/// Orders constructor parameters: required, then with defaults, then optional (nullable, no default), then super.
class SortConstructorParams extends StarterLintRule {
  const SortConstructorParams() : super(code: _code);

  static const _code = LintCode(
    name: 'sort_constructor_params',
    problemMessage:
        'Constructor parameters should be ordered: required → defaults → optional → super.',
    correctionMessage:
        'Reorder parameters: required first, then defaults, optional, super.key last.',
    errorSeverity: DiagnosticSeverity.INFO,
  );

  @override
  void runRule(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    context.registry.addConstructorDeclaration((node) {
      final parameters = node.parameters.parameters;

      if (parameters.length < 2) {
        return;
      }

      final namedParams = parameters.where((p) => p.isNamed).toList();

      if (namedParams.length < 2) {
        return;
      }

      if (!_isCorrectlyOrdered(namedParams)) {
        reporter.atNode(node.parameters, _code);
      }
    });
  }

  bool _isCorrectlyOrdered(List<FormalParameter> params) {
    var currentCategory = _ParamCategory.required;

    for (final param in params) {
      final category = _getCategory(param);

      if (category.index < currentCategory.index) {
        return false;
      }

      currentCategory = category;
    }

    return true;
  }

  _ParamCategory _getCategory(FormalParameter param) {
    // `required super.child` counts as required: always_put_required_named_parameters_first forces it to the front.
    if (param is SuperFormalParameter) {
      return param.isRequired
          ? _ParamCategory.required
          : _ParamCategory.superParam;
    }

    if (param is DefaultFormalParameter) {
      final normalParam = param.parameter;

      if (normalParam is SuperFormalParameter) {
        return param.isRequired
            ? _ParamCategory.required
            : _ParamCategory.superParam;
      }

      if (param.defaultValue != null) {
        return _ParamCategory.withDefault;
      }

      if (param.isRequired) {
        return _ParamCategory.required;
      }

      return _ParamCategory.optional;
    }

    return _ParamCategory.required;
  }
}

enum _ParamCategory {
  required, // required this.x
  withDefault, // this.x = value
  optional, // this.x (nullable, no default)
  superParam, // super.key
}
