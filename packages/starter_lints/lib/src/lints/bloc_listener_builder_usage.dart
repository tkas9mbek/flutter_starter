import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart' show DiagnosticSeverity;
import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';
import 'package:starter_lints/src/starter_lint_rule.dart';

/// Flags legacy Freezed 2 pattern methods (`when`, `maybeWhen`, `whenOrNull`, `maybeMap`, `mapOrNull`) anywhere in
/// the `listener` or `builder` of a `BlocListener`, `BlocBuilder` or `BlocConsumer` (BLOC-6, BLOC-7):
/// a listener uses `if-case` / `is`, a builder an exhaustive `switch` over the sealed state.
class BlocListenerBuilderUsage extends StarterLintRule {
  const BlocListenerBuilderUsage() : super(code: _listenerCode);

  static const _listenerCode = LintCode(
    name: 'bloc_listener_builder_usage',
    problemMessage:
        'A BlocListener matches the sealed state with if-case, not Freezed pattern methods.',
    correctionMessage:
        'Write `if (state case FailureXState(:final exception)) { ... }` instead.',
    errorSeverity: DiagnosticSeverity.INFO,
  );

  static const _builderCode = LintCode(
    name: 'bloc_listener_builder_usage',
    problemMessage:
        'A BlocBuilder matches the sealed state with an exhaustive switch, not Freezed pattern methods.',
    correctionMessage:
        'Return `switch (state) { LoadingXState() => ..., SuccessXState() => ... }` instead.',
    errorSeverity: DiagnosticSeverity.INFO,
  );

  static const _widgets = {'BlocListener', 'BlocBuilder', 'BlocConsumer'};

  @override
  void runRule(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    context.registry.addInstanceCreationExpression((node) {
      // The lexeme excludes type arguments and an import prefix.
      if (!_widgets.contains(node.constructorName.type.name.lexeme)) {
        return;
      }

      for (final argument
          in node.argumentList.arguments.whereType<NamedExpression>()) {
        final code = switch (argument.name.label.name) {
          'listener' => _listenerCode,
          'builder' => _builderCode,
          _ => null,
        };

        if (code != null) {
          argument.expression.accept(
            _LegacyPatternCallVisitor((call) => reporter.atNode(call, code)),
          );
        }
      }
    });
  }
}

class _LegacyPatternCallVisitor extends RecursiveAstVisitor<void> {
  _LegacyPatternCallVisitor(this.onCall);

  // `map` is left out: it is far more often Iterable.map.
  static const _legacyMethods = {
    'when',
    'maybeWhen',
    'whenOrNull',
    'maybeMap',
    'mapOrNull',
  };

  final void Function(MethodInvocation call) onCall;

  @override
  void visitMethodInvocation(MethodInvocation node) {
    // A target-less `when(...)` is a top-level function (mocktail), not a state method.
    if (node.target != null && _legacyMethods.contains(node.methodName.name)) {
      onCall(node);
    }

    super.visitMethodInvocation(node);
  }
}
