import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/error/error.dart' show DiagnosticSeverity;
import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';
import 'package:starter_lints/src/layer_paths.dart';
import 'package:starter_lints/src/starter_lint_rule.dart';

/// A file's name must match the snake_case name of one of its public classes, enums or mixins.
///
/// Extra event/state or helper classes are fine; extension-only, function-only, part files and files outside `lib/`
/// are ignored.
class MatchFileNameToClass extends StarterLintRule {
  const MatchFileNameToClass() : super(code: _code);

  static const _code = LintCode(
    name: 'match_file_name_to_class',
    problemMessage: 'File name does not match its main class/enum/mixin name.',
    correctionMessage:
        'Rename the file to the snake_case of its main declaration, or rename '
        'the declaration to match the file.',
    errorSeverity: DiagnosticSeverity.INFO,
  );

  static final _acronymBoundary = RegExp('([A-Z]+)([A-Z][a-z])');
  static final _wordBoundary = RegExp('([a-z0-9])([A-Z])');

  @override
  void runRule(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    final path = resolver.source.uri.path;
    final fileName = path.split('/').last;

    // Scripts outside lib/ (utils/, tool/) are named after the command they run.
    if (libFolders(path) == null ||
        isGeneratedOrTest(path) ||
        fileName.endsWith('.gen.dart') ||
        fileName.endsWith('.mocks.dart')) {
      return;
    }

    final expectedBase = fileName.substring(
      0,
      fileName.length - '.dart'.length,
    );

    context.registry.addCompilationUnit((unit) {
      if (unit.directives.any((directive) => directive is PartOfDirective)) {
        return;
      }

      final primaries = unit.declarations
          .map(_primaryName)
          .nonNulls
          .where((name) => !name.lexeme.startsWith('_'))
          .toList();

      if (primaries.isEmpty ||
          primaries.any((name) => _toSnakeCase(name.lexeme) == expectedBase)) {
        return;
      }

      reporter.atToken(primaries.first, _code);
    });
  }

  Token? _primaryName(CompilationUnitMember declaration) =>
      switch (declaration) {
        ClassDeclaration(:final name) => name,
        EnumDeclaration(:final name) => name,
        MixinDeclaration(:final name) => name,
        _ => null,
      };

  String _toSnakeCase(String name) => name
      .replaceAllMapped(_acronymBoundary, (match) => '${match[1]}_${match[2]}')
      .replaceAllMapped(_wordBoundary, (match) => '${match[1]}_${match[2]}')
      .toLowerCase();
}
