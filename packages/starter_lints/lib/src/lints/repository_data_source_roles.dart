import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/error/error.dart' show DiagnosticSeverity;
import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';
import 'package:starter_lints/src/layer_paths.dart';
import 'package:starter_lints/src/starter_lint_rule.dart';

/// Flags an abstract `*Repository` (A1), a concrete `*DataSource` in `domain/` and an abstract `*DataSource` in
/// `data/` (A2): a Repository is concrete; a DataSource is abstract in `domain/` and implemented in `data/`.
///
/// `abstract`, `interface` and `sealed` count as abstract. Mock twins (`mock/` folder, `mock_*`/`fake_*` file,
/// `Mock*`/`Fake*` class) are skipped.
class RepositoryDataSourceRoles extends StarterLintRule {
  const RepositoryDataSourceRoles() : super(code: _code);

  static const _code = LintCode(
    name: 'repository_data_source_roles',
    problemMessage:
        'Repository/DataSource role does not match the class shape or folder.',
    correctionMessage:
        'Make a Repository concrete; keep an abstract DataSource in domain/ '
        'and its implementations in data/.',
    errorSeverity: DiagnosticSeverity.ERROR,
  );

  @override
  void runRule(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    final path = resolver.source.uri.path;
    final folders = libFolders(path);

    if (folders == null || isGeneratedOrTest(path) || isTwinFile(path)) {
      return;
    }

    void check(
      Token name, {
      required Token? abstractKeyword,
      required Token? interfaceKeyword,
      required Token? sealedKeyword,
    }) {
      final lexeme = name.lexeme;

      if (lexeme.startsWith('Mock') || lexeme.startsWith('Fake')) {
        return;
      }

      final isAbstract =
          abstractKeyword != null ||
          interfaceKeyword != null ||
          sealedKeyword != null;
      final isDataSource = lexeme.endsWith('DataSource');
      final isMisplaced =
          (lexeme.endsWith('Repository') && isAbstract) ||
          (isDataSource && !isAbstract && folders.contains('domain')) ||
          (isDataSource && isAbstract && folders.contains('data'));

      if (isMisplaced) {
        reporter.atToken(name, _code);
      }
    }

    context.registry
      ..addClassDeclaration(
        (node) => check(
          node.name,
          abstractKeyword: node.abstractKeyword,
          interfaceKeyword: node.interfaceKeyword,
          sealedKeyword: node.sealedKeyword,
        ),
      )
      ..addClassTypeAlias(
        (node) => check(
          node.name,
          abstractKeyword: node.abstractKeyword,
          interfaceKeyword: node.interfaceKeyword,
          sealedKeyword: node.sealedKeyword,
        ),
      );
  }
}
