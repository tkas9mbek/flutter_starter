import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/error/error.dart' show DiagnosticSeverity;
import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';
import 'package:starter_lints/src/layer_paths.dart';
import 'package:starter_lints/src/starter_lint_rule.dart';

/// Flags an import or export of a `data/` file (its `mock/` twins included, any package) from a file under `ui/`.
///
/// A relative import that climbs into `data/` counts; a file merely named `data.dart` does not. The shared
/// exceptions in `package:starter_toolkit/data/exceptions/` are exempt.
class UiSkipsDataLayer extends StarterLintRule {
  const UiSkipsDataLayer() : super(code: _code);

  static const _code = LintCode(
    name: 'ui_skips_data_layer',
    problemMessage:
        'A ui/ file imports a data/ file and skips the domain layer.',
    correctionMessage:
        'Go through a BLoC and a domain repository instead of the data layer.',
    errorSeverity: DiagnosticSeverity.ERROR,
  );

  // `AppException` is the shared error vocabulary every layer catches (A5), not a data-layer detail.
  static const _sharedExceptions = 'package:starter_toolkit/data/exceptions/';

  @override
  void runRule(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    final fileUri = resolver.source.uri;
    final path = fileUri.path;

    if (isGeneratedOrTest(path) ||
        !(libFolders(path)?.contains('ui') ?? false)) {
      return;
    }

    void check(NamespaceDirective node) {
      final uri = node.uri.stringValue;

      if (uri != null && _inDataFolder(fileUri, uri)) {
        reporter.atNode(node.uri, _code);
      }
    }

    context.registry
      ..addImportDirective(check)
      ..addExportDirective(check);
  }

  bool _inDataFolder(Uri fileUri, String uri) {
    if (uri.startsWith(_sharedExceptions)) {
      return false;
    }

    if (uri.startsWith('package:')) {
      final folders = uri.split('/')
        ..removeAt(0)
        ..removeLast();

      return folders.contains('data');
    }

    if (uri.contains(':')) {
      return false;
    }

    return libFolders(fileUri.resolve(uri).path)?.contains('data') ?? false;
  }
}
