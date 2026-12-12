import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/error/error.dart' show DiagnosticSeverity;
import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';
import 'package:starter_lints/src/layer_paths.dart';
import 'package:starter_lints/src/starter_lint_rule.dart';

/// Flags a hand-written `copyWith` in a non-@freezed `*State` class under `ui/**/bloc/`.
class NoManualCopyWith extends StarterLintRule {
  const NoManualCopyWith() : super(code: _code);

  static const _code = LintCode(
    name: 'no_manual_copy_with',
    problemMessage: 'Hand-written copyWith in a BLoC state class.',
    correctionMessage:
        'Annotate the state with @freezed and use the generated copyWith.',
    errorSeverity: DiagnosticSeverity.INFO,
  );

  @override
  void runRule(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    final path = resolver.source.uri.path;

    if (isGeneratedOrTest(path) || !_isUnderUiBloc(libFolders(path))) {
      return;
    }

    context.registry.addClassDeclaration((node) {
      if (!node.name.lexeme.endsWith('State') || _isFreezed(node)) {
        return;
      }

      for (final member in node.members.whereType<MethodDeclaration>()) {
        if (member.name.lexeme == 'copyWith') {
          reporter.atToken(member.name, _code);
        }
      }
    });
  }

  bool _isUnderUiBloc(List<String>? folders) {
    final ui = folders?.indexOf('ui') ?? -1;

    return ui >= 0 && folders!.skip(ui + 1).contains('bloc');
  }

  bool _isFreezed(ClassDeclaration node) => node.metadata.any(
    (annotation) =>
        annotation.name.name == 'freezed' || annotation.name.name == 'Freezed',
  );
}
