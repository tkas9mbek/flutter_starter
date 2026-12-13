import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/error/error.dart' show DiagnosticSeverity;
import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';
import 'package:starter_lints/src/layer_paths.dart';
import 'package:starter_lints/src/starter_lint_rule.dart';

/// Flags hand-written BLoC event/state hierarchies (sealed/abstract bases, subclasses, implementers).
/// Only bloc files are checked: under a `bloc(s)`/`cubit` or `*_bloc`/`*_cubit` dir, or a `_bloc`/`_cubit` file.
class NoManualBlocHierarchy extends StarterLintRule {
  const NoManualBlocHierarchy() : super(code: _code);

  static const _code = LintCode(
    name: 'no_manual_bloc_hierarchy',
    problemMessage:
        'BLoC events and states should be @freezed, not a hand-written class hierarchy.',
    correctionMessage:
        'Declare one @freezed sealed class with a factory per event/state.',
    errorSeverity: DiagnosticSeverity.INFO,
  );

  // Directory-based: `*_state.dart` alone also matches widgets (`EmptyState`) and analytics models.
  static final _blocDir = RegExp(r'^(\w+_)?(bloc|blocs|cubit)$');

  @override
  void runRule(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    final path = resolver.source.uri.path;
    final isBlocFile =
        (sourceFolders(path)?.any(_blocDir.hasMatch) ?? false) ||
        path.endsWith('_bloc.dart') ||
        path.endsWith('_cubit.dart');

    if (isGeneratedOrTest(path) || !isBlocFile) {
      return;
    }

    context.registry.addClassDeclaration((node) {
      final name = node.name.lexeme;

      if ((!name.endsWith('Event') && !name.endsWith('State')) ||
          _isFreezed(node)) {
        return;
      }

      final superclass = node.extendsClause?.superclass.name.lexeme;

      // Flutter's `State<T>` and `*Widget` subclasses (`EmptyState`) are widgets, not BLoC states.
      if (superclass == 'State' || (superclass?.endsWith('Widget') ?? false)) {
        return;
      }

      final isManual =
          node.sealedKeyword != null ||
          node.abstractKeyword != null ||
          superclass != null ||
          node.implementsClause != null;

      if (isManual) {
        reporter.atToken(node.name, _code);
      }
    });
  }

  bool _isFreezed(ClassDeclaration node) => node.metadata.any(
    (annotation) =>
        annotation.name.name == 'freezed' || annotation.name.name == 'Freezed',
  );
}
