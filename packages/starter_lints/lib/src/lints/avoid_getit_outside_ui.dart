import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/error/error.dart' show DiagnosticSeverity;
import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';
import 'package:starter_lints/src/layer_paths.dart';
import 'package:starter_lints/src/starter_lint_rule.dart';

/// Forbids the service locator (`sl`, `getIt`, `GetIt.I`, `GetIt.instance`) in `data/`, `domain/`, `model/` and in BLoCs:
/// those take dependencies through the constructor. `configs/` and `di/` register the graph and are exempt.
class AvoidGetitOutsideUi extends StarterLintRule {
  const AvoidGetitOutsideUi() : super(code: _code);

  static const _code = LintCode(
    name: 'avoid_getit_outside_ui',
    problemMessage:
        'GetIt is not allowed in data/domain/model layers or in a BLoC.',
    correctionMessage:
        'Inject the dependency through the constructor; resolve it with sl '
        'only in widgets, screens, routes and configs/ modules.',
    errorSeverity: DiagnosticSeverity.ERROR,
  );

  static const _layerFolders = {'data', 'domain', 'model'};
  static const _exemptFolders = {'configs', 'di'};
  static const _locatorMembers = {'I', 'instance'};
  static const _locatorVariables = {'sl', 'getIt'};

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
        folders.any(_exemptFolders.contains)) {
      return;
    }

    final inLayer = folders.any(_layerFolders.contains);

    context.registry.addSimpleIdentifier((node) {
      if (_isLocatorLookup(node) && (inLayer || _isInsideBloc(node))) {
        reporter.atNode(node, _code);
      }
    });
  }

  bool _isLocatorLookup(SimpleIdentifier node) {
    // A `show sl` combinator or a `[sl]` doc reference is not a lookup.
    if (node.parent is Combinator ||
        node.thisOrAncestorOfType<Comment>() != null) {
      return false;
    }

    if (!_locatorMembers.contains(node.name)) {
      return _locatorVariables.contains(node.name);
    }

    // `GetIt.I` parses as a prefixed identifier, `GetIt.I<T>()` as a method call on `GetIt`.
    final target = switch (node.parent) {
      PrefixedIdentifier(:final prefix, :final identifier)
          when identifier == node =>
        prefix,
      MethodInvocation(:final target, :final methodName)
          when methodName == node =>
        target,
      PropertyAccess(:final target, :final propertyName)
          when propertyName == node =>
        target,
      _ => null,
    };

    return target is SimpleIdentifier && target.name == 'GetIt';
  }

  bool _isInsideBloc(AstNode node) {
    final superclass = node
        .thisOrAncestorOfType<ClassDeclaration>()
        ?.extendsClause
        ?.superclass
        .name
        .lexeme;

    return superclass != null &&
        (superclass.endsWith('Bloc') || superclass.endsWith('Cubit'));
  }
}
