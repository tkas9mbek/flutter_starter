import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/error/error.dart' show DiagnosticSeverity;
import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';
import 'package:starter_lints/src/layer_paths.dart';
import 'package:starter_lints/src/starter_lint_rule.dart';

/// Warns when a class exceeds 100 lines; a guideline, as some classes legitimately exceed it.
class ClassSizeWarning extends StarterLintRule {
  const ClassSizeWarning() : super(code: _code);

  static const _code = LintCode(
    name: 'class_size_warning',
    problemMessage: 'Class exceeds 100 lines. Consider splitting for SRP.',
    correctionMessage:
        'Check if the class has multiple responsibilities that can be extracted.',
    errorSeverity: DiagnosticSeverity.INFO,
  );

  static const _maxLines = 100;
  static const _exemptFolders = {'example', 'external', 'l10n'};

  @override
  void runRule(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    final path = resolver.source.uri.path;
    final folders = sourceFolders(path) ?? const [];

    if (path.endsWith('.g.dart') ||
        path.endsWith('.freezed.dart') ||
        path.endsWith('.config.dart') ||
        folders.any(_exemptFolders.contains)) {
      return;
    }

    context.registry.addClassDeclaration((node) {
      final unit = node.root as CompilationUnit;
      final lineInfo = unit.lineInfo;

      final startLine = lineInfo.getLocation(node.offset).lineNumber;
      final endLine = lineInfo.getLocation(node.end).lineNumber;
      final lineCount = endLine - startLine + 1;

      if (lineCount > _maxLines) {
        reporter.atNode(node, _code);
      }
    });
  }
}
