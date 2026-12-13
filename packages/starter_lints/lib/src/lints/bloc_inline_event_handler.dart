import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/error/error.dart' show DiagnosticSeverity;
import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';
import 'package:starter_lints/src/layer_paths.dart';
import 'package:starter_lints/src/starter_lint_rule.dart';

/// Flags `on<XEvent>(...)` handlers in a BLoC that are inline closures with logic instead of an `_onX` method.
/// Allowed: a tear-off (`_onX`), a closure that only calls one own method (`(e, emit) => _onX(e, emit)`), and one
/// that only subscribes with `emit.forEach` / `emit.onEach` (the stream shape in `docs/ai-context/bloc.md`).
class BlocInlineEventHandler extends StarterLintRule {
  const BlocInlineEventHandler() : super(code: _code);

  static const _code = LintCode(
    name: 'bloc_inline_event_handler',
    problemMessage: 'Inline event handler with logic in on<Event>(...).',
    correctionMessage:
        'Register a method instead: on<XEvent>(_onX) with a dedicated _onX(event, emit).',
    errorSeverity: DiagnosticSeverity.INFO,
  );

  static const _emitSubscriptions = {'forEach', 'onEach'};

  @override
  void runRule(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    if (isGeneratedOrTest(resolver.source.uri.path)) {
      return;
    }

    context.registry.addMethodInvocation((node) {
      final target = node.target;

      if (node.methodName.name != 'on' ||
          node.typeArguments == null ||
          (target != null && target is! ThisExpression) ||
          !_isInsideBloc(node)) {
        return;
      }

      final handler = node.argumentList.arguments.firstOrNull;

      if (handler is FunctionExpression && !_isDelegation(handler)) {
        reporter.atNode(handler, _code);
      }
    });
  }

  bool _isInsideBloc(AstNode node) {
    final superclass = node
        .thisOrAncestorOfType<ClassDeclaration>()
        ?.extendsClause
        ?.superclass
        .name
        .lexeme;

    return superclass != null && superclass.endsWith('Bloc');
  }

  bool _isDelegation(FunctionExpression handler) {
    final body = handler.body;
    final emitName = handler.parameters?.parameters
        .elementAtOrNull(1)
        ?.name
        ?.lexeme;

    bool isAllowed(Expression expression) =>
        _isOwnMethodCall(expression) ||
        _isEmitSubscription(expression, emitName);

    if (body is ExpressionFunctionBody) {
      return isAllowed(body.expression);
    }

    if (body is! BlockFunctionBody || body.block.statements.length != 1) {
      return false;
    }

    final expression = switch (body.block.statements.single) {
      ExpressionStatement(:final expression) => expression,
      ReturnStatement(:final expression) => expression,
      _ => null,
    };

    return expression != null && isAllowed(expression);
  }

  bool _isEmitSubscription(Expression expression, String? emitName) {
    final call = expression is AwaitExpression
        ? expression.expression
        : expression;

    return call is MethodInvocation &&
        call.target is SimpleIdentifier &&
        (call.target! as SimpleIdentifier).name == emitName &&
        _emitSubscriptions.contains(call.methodName.name);
  }

  bool _isOwnMethodCall(Expression expression) {
    final call = expression is AwaitExpression
        ? expression.expression
        : expression;

    if (call is! MethodInvocation) {
      return false;
    }

    final target = call.target;

    return (target == null || target is ThisExpression) &&
        call.methodName.name != 'emit';
  }
}
