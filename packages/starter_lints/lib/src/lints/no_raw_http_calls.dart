import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart' show DiagnosticSeverity;
import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';
import 'package:starter_lints/src/layer_paths.dart';
import 'package:starter_lints/src/starter_lint_rule.dart';

/// Flags a request call on a `package:dio` `Dio` (by resolved type) outside the HTTP plumbing.
///
/// Exempt: `starter_toolkit/lib/data/{client,interceptor}/`, the app's `lib/core/data/` and mock twins.
class NoRawHttpCalls extends StarterLintRule {
  const NoRawHttpCalls() : super(code: _code);

  static const _code = LintCode(
    name: 'no_raw_http_calls',
    problemMessage: 'A raw Dio request outside the HTTP client layer.',
    correctionMessage:
        'Use ApiClient (requestJson/request) from a DataSource instead of Dio.',
    errorSeverity: DiagnosticSeverity.ERROR,
  );

  static const _exemptPaths = [
    '/starter_toolkit/lib/data/client/',
    '/starter_toolkit/lib/data/interceptor/',
  ];

  /// Every `Dio` member that sends a request (dio 5.x `DioMixin`), the `*Uri` twins included.
  static const _requestMethods = {
    'get',
    'getUri',
    'post',
    'postUri',
    'put',
    'putUri',
    'patch',
    'patchUri',
    'delete',
    'deleteUri',
    'head',
    'headUri',
    'request',
    'requestUri',
    'fetch',
    'download',
    'downloadUri',
  };

  @override
  void runRule(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    final path = resolver.source.uri.path;
    final folders = libFolders(path);

    if (folders == null ||
        isGeneratedOrTest(path) ||
        isTwinFile(path) ||
        _isCoreData(folders) ||
        _exemptPaths.any(path.contains)) {
      return;
    }

    context.registry.addMethodInvocation((node) {
      if (_requestMethods.contains(node.methodName.name) &&
          _isDio(node.realTarget?.staticType)) {
        reporter.atNode(node, _code);
      }
    });
  }

  bool _isCoreData(List<String> folders) =>
      folders.length >= 2 && folders[0] == 'core' && folders[1] == 'data';

  bool _isDio(DartType? type) =>
      type is InterfaceType &&
      [type, ...type.allSupertypes].any(
        (candidate) =>
            candidate.element.name == 'Dio' &&
            candidate.element.library.uri.toString().startsWith('package:dio/'),
      );
}
