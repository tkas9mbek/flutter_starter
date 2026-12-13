import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/error/error.dart' show DiagnosticSeverity;
import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';
import 'package:starter_lints/src/starter_lint_rule.dart';

/// Requires a spread after if/for in collections: `if (cond) ...[Widget()]`, not `if (cond) Widget()`.
class AlwaysSpreadInCollections extends StarterLintRule {
  const AlwaysSpreadInCollections() : super(code: _code);

  static const _code = LintCode(
    name: 'always_spread_in_collections',
    problemMessage:
        'Use spread operator with if/for in collections: if (cond) ...[Widget()]',
    correctionMessage: 'Wrap the element in a spread: if (cond) ...[element]',
    errorSeverity: DiagnosticSeverity.INFO,
  );

  @override
  void runRule(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    context.registry
      ..addListLiteral((node) {
        for (final element in node.elements) {
          _checkElement(element, reporter);
        }
      })
      // Set and map comprehensions (`{for (…) key: value}`) stay idiomatic; only their if-branches need a spread.
      ..addSetOrMapLiteral((node) {
        for (final element in node.elements.whereType<IfElement>()) {
          _checkElement(element, reporter);
        }
      });
  }

  void _checkElement(CollectionElement element, DiagnosticReporter reporter) {
    if (element is IfElement) {
      final thenElement = element.thenElement;

      if (thenElement is! SpreadElement) {
        reporter.atNode(element, _code);
      }

      final elseElement = element.elseElement;

      if (elseElement is IfElement) {
        // An else-if branch is checked like a top-level if.
        _checkElement(elseElement, reporter);
      } else if (elseElement != null && elseElement is! SpreadElement) {
        reporter.atNode(element, _code);
      }
    }

    if (element is ForElement) {
      final body = element.body;

      if (body is! SpreadElement) {
        reporter.atNode(element, _code);
      }
    }
  }
}
