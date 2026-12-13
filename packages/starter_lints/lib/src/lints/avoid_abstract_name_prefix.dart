import 'package:analyzer/error/error.dart' show DiagnosticSeverity;
import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';
import 'package:starter_lints/src/layer_paths.dart';
import 'package:starter_lints/src/starter_lint_rule.dart';

/// Flags abstract types (abstract/sealed/interface/mixin classes, mixins) prefixed `I`/`Abstract`: `ITaskDataSource`.
class AvoidAbstractNamePrefix extends StarterLintRule {
  const AvoidAbstractNamePrefix() : super(code: _code);

  static const _code = LintCode(
    name: 'avoid_abstract_name_prefix',
    problemMessage: 'Avoid "I"/"Abstract" prefixes on abstract types.',
    correctionMessage: 'Rename: ITaskDataSource → TaskDataSource.',
    errorSeverity: DiagnosticSeverity.INFO,
  );

  // `I` must be followed by an upper and a lower letter so acronyms like `IOSSettings` or `IBANValidator` pass.
  static final _prefix = RegExp('^_?(I[A-Z][a-z]|Abstract[A-Z])');

  @override
  void runRule(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    if (isGeneratedOrTest(resolver.source.uri.path)) {
      return;
    }

    context.registry
      ..addClassDeclaration((node) {
        final isAbstractType =
            node.abstractKeyword != null ||
            node.sealedKeyword != null ||
            node.interfaceKeyword != null ||
            node.mixinKeyword != null;

        if (isAbstractType && _prefix.hasMatch(node.name.lexeme)) {
          reporter.atToken(node.name, _code);
        }
      })
      ..addMixinDeclaration((node) {
        if (_prefix.hasMatch(node.name.lexeme)) {
          reporter.atToken(node.name, _code);
        }
      });
  }
}
