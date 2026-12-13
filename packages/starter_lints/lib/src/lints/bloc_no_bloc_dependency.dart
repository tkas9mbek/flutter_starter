import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart' show DiagnosticSeverity;
import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';
import 'package:starter_lints/src/starter_lint_rule.dart';

/// Warns when a BLoC or Cubit (any `BlocBase` subtype) takes another one as a field or constructor parameter.
/// BLoCs stay independent; coordinate them in the UI layer (MultiBlocListener) instead.
class BlocNoBlocDependency extends StarterLintRule {
  const BlocNoBlocDependency() : super(code: _code);

  static const _code = LintCode(
    name: 'bloc_no_bloc_dependency',
    problemMessage:
        'BLoCs should not depend on other BLoCs. Use UI layer for coordination.',
    correctionMessage:
        'Remove BLoC dependency and use MultiBlocListener in UI instead.',
    errorSeverity: DiagnosticSeverity.WARNING,
  );

  @override
  void runRule(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    context.registry.addClassDeclaration((node) {
      final element = node.declaredFragment?.element;

      if (element == null || !_isBloc(element.thisType)) {
        return;
      }

      for (final member in node.members) {
        if (member is FieldDeclaration) {
          _checkField(member, reporter);
        }

        if (member is ConstructorDeclaration) {
          _checkConstructor(member, reporter);
        }
      }
    });
  }

  void _checkField(FieldDeclaration field, DiagnosticReporter reporter) {
    final types = field.fields.variables.map(
      (variable) => variable.declaredFragment?.element.type,
    );

    if (types.any(_isBloc)) {
      reporter.atNode(field, _code);
    }
  }

  void _checkConstructor(
    ConstructorDeclaration constructor,
    DiagnosticReporter reporter,
  ) {
    for (final param in constructor.parameters.parameters) {
      // Named and optional parameters arrive wrapped in a DefaultFormalParameter.
      final inner = param is DefaultFormalParameter ? param.parameter : param;

      if (_isBloc(inner.declaredFragment?.element.type)) {
        reporter.atNode(param, _code);
      }
    }
  }

  // Any subtype of `BlocBase` from package:bloc (Bloc, Cubit, a project base class), nullable or not.
  bool _isBloc(DartType? type) =>
      type is InterfaceType &&
      [type, ...type.allSupertypes].any(
        (candidate) =>
            candidate.element.name == 'BlocBase' &&
            candidate.element.library.uri.toString().startsWith(
              'package:bloc/',
            ),
      );
}
