import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/error/error.dart' show DiagnosticSeverity;
import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';
import 'package:starter_lints/src/starter_lint_rule.dart';

/// Requires a blank line before an `emit(...)` statement that follows another statement in the same block (BLOC-12).
/// `return emit(...)` is covered by `blank_line_before_return`.
class BlankLineBeforeEmit extends StarterLintRule {
  const BlankLineBeforeEmit() : super(code: _code);

  static const _code = LintCode(
    name: 'blank_line_before_emit',
    problemMessage: 'Add a blank line before emit().',
    correctionMessage: 'Insert an empty line before the emit call.',
    errorSeverity: DiagnosticSeverity.INFO,
  );

  @override
  void runRule(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    context.registry.addExpressionStatement((node) {
      final parent = node.parent;

      if (parent is! Block || !_isEmit(node.expression)) {
        return;
      }

      final index = parent.statements.indexOf(node);

      if (index <= 0) {
        return;
      }

      final lineInfo = (node.root as CompilationUnit).lineInfo;
      // A comment right above the call belongs to it, so the blank line goes above the comment.
      final start = node.beginToken.precedingComments?.offset ?? node.offset;
      final emitLine = lineInfo.getLocation(start).lineNumber;
      final previousEndLine = lineInfo
          .getLocation(parent.statements[index - 1].end)
          .lineNumber;

      if (emitLine - previousEndLine < 2) {
        reporter.atNode(node, _code);
      }
    });
  }

  // `emit(state)` on the handler's `Emitter` parameter, also behind `await`; `emit.forEach` is not one.
  bool _isEmit(Expression expression) => switch (expression) {
    AwaitExpression(:final expression) => _isEmit(expression),
    MethodInvocation(
      target: null,
      methodName: SimpleIdentifier(name: 'emit'),
    ) =>
      true,
    FunctionExpressionInvocation(function: SimpleIdentifier(name: 'emit')) =>
      true,
    _ => false,
  };
}
