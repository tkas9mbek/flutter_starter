import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart' show DiagnosticSeverity;
import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';
import 'package:starter_lints/src/starter_lint_rule.dart';

/// Forbids mutable instance fields on any BLoC or Cubit (any `BlocBase` subtype): a non-final field, or a final
/// `List` / `Map` / `Set` whose contents can change. Lifecycle infrastructure is exempt (BLOC-1):
/// `StreamSubscription`, `StreamController`, `Timer`, `CancelToken`, also inside a collection.
class AvoidMutableBlocFields extends StarterLintRule {
  const AvoidMutableBlocFields() : super(code: _code);

  static const _code = LintCode(
    name: 'avoid_mutable_bloc_fields',
    problemMessage:
        'BLoC and Cubit classes must not have mutable instance fields.',
    correctionMessage:
        'Move mutable data into the Freezed state class. Mark this field '
        'final, or expose it through a state property.',
    errorSeverity: DiagnosticSeverity.WARNING,
  );

  static const _exemptTypes = {
    'StreamSubscription',
    'StreamController',
    'Timer',
    'CancelToken',
  };
  static const _mutableCollections = {'List', 'Map', 'Set'};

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
        if (member is! FieldDeclaration || member.isStatic) {
          continue;
        }

        final fields = member.fields;

        if (fields.isConst) {
          continue;
        }

        final isMutable = fields.variables.any((variable) {
          final type = variable.declaredFragment?.element.type;

          if (_isExempt(type)) {
            return false;
          }

          return !fields.isFinal || _isMutableCollection(type);
        });

        if (isMutable) {
          reporter.atNode(member, _code);
        }
      }
    });
  }

  // Resolved, so `async.StreamSubscription<int>?` behind an import prefix is still recognised.
  bool _isExempt(DartType? type) =>
      type is InterfaceType &&
      (_exemptTypes.contains(type.element.name) ||
          (_isMutableCollection(type) &&
              type.typeArguments.isNotEmpty &&
              _isExempt(type.typeArguments.last)));

  bool _isMutableCollection(DartType? type) =>
      type is InterfaceType &&
      _mutableCollections.contains(type.element.name) &&
      type.element.library.isDartCore;

  bool _isBloc(DartType type) =>
      type is InterfaceType &&
      [type, ...type.allSupertypes].any(
        (candidate) =>
            candidate.element.name == 'BlocBase' &&
            candidate.element.library.uri.toString().startsWith(
              'package:bloc/',
            ),
      );
}
