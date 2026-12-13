import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/error/error.dart' show DiagnosticSeverity;
import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';
import 'package:starter_lints/src/layer_paths.dart';
import 'package:starter_lints/src/starter_lint_rule.dart';

/// Forbids `Color(...)`, `Colors.X`, `CupertinoColors.X` (also behind an import prefix) and palette `AppColors.X`
/// (except `AppColors.transparent`) outside `theme/`, `constants/`, `tokens/` and `converters/` folders.
/// Colors flow through `ThemeProvider` role tokens so the app follows light/dark themes and the design system.
class NoHardcodedColors extends StarterLintRule {
  const NoHardcodedColors() : super(code: _code);

  static const _code = LintCode(
    name: 'no_hardcoded_colors',
    problemMessage:
        'Hardcoded color values are not allowed outside theme/constants.',
    correctionMessage:
        'Use a ThemeProvider.of(context).theme role token instead; of the '
        'AppColors palette only AppColors.transparent is allowed.',
    errorSeverity: DiagnosticSeverity.WARNING,
  );

  static const _allowedFolders = {'theme', 'constants', 'tokens', 'converters'};

  @override
  void runRule(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    final folders = sourceFolders(resolver.path.replaceAll(r'\', '/'));

    if (folders != null && folders.any(_allowedFolders.contains)) {
      return;
    }

    context.registry.addInstanceCreationExpression((node) {
      final typeName = node.constructorName.type.qualifiedName;

      if (_isColorType(typeName)) {
        reporter.atNode(node, _code);
      }
    });

    context.registry.addPrefixedIdentifier((node) {
      final prefix = node.prefix.name;
      final member = node.identifier.name;

      if (_colorClasses.contains(prefix) ||
          (prefix == _palette && member != _allowedPaletteColor)) {
        reporter.atNode(node, _code);
      }

      // `material.Colors.red` is a property access on the prefixed `material.Colors`.
      final parent = node.parent;

      if (_colorClasses.contains(member) &&
          parent is PropertyAccess &&
          parent.target == node) {
        reporter.atNode(parent, _code);
      }
    });
  }

  static const _colorClasses = {'Colors', 'CupertinoColors'};
  static const _palette = 'AppColors';
  static const _allowedPaletteColor = 'transparent';

  bool _isColorType(String typeName) {
    return typeName == 'Color' ||
        typeName == 'ColorSwatch' ||
        typeName.endsWith('.Color') ||
        typeName.endsWith('.ColorSwatch');
  }
}

extension on NamedType {
  String get qualifiedName {
    final importPrefix = this.importPrefix?.name.lexeme;
    final name = this.name.lexeme;

    return importPrefix == null ? name : '$importPrefix.$name';
  }
}
