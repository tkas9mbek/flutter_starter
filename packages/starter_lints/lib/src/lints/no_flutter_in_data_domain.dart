import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/error/error.dart' show DiagnosticSeverity;
import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';
import 'package:starter_lints/src/layer_paths.dart';
import 'package:starter_lints/src/starter_lint_rule.dart';

/// Forbids importing or exporting Flutter (and Flutter-only packages) in a `data/` or `domain/` folder below `lib/`.
/// Only the presentation layer may depend on Flutter, so data and domain stay pure Dart and testable without widgets.
class NoFlutterInDataDomain extends StarterLintRule {
  const NoFlutterInDataDomain() : super(code: _code);

  static const _code = LintCode(
    name: 'no_flutter_in_data_domain',
    problemMessage: 'Flutter imports are not allowed in data or domain layers.',
    correctionMessage:
        'Move Flutter-dependent code to the presentation layer, or use '
        'package:meta / dart:developer instead.',
    errorSeverity: DiagnosticSeverity.ERROR,
  );

  static const _layerFolders = {'data', 'domain'};

  static const _forbiddenImportPrefixes = <String>[
    'package:flutter/',
    'package:flutter_bloc/',
    'package:starter_uikit/',
    'dart:ui',
  ];

  @override
  void runRule(
    CustomLintResolver resolver,
    DiagnosticReporter reporter,
    CustomLintContext context,
  ) {
    final folders = libFolders(resolver.path.replaceAll(r'\', '/'));

    if (folders == null || !folders.any(_layerFolders.contains)) {
      return;
    }

    void check(NamespaceDirective node) {
      final uri = node.uri.stringValue;

      if (uri != null && _forbiddenImportPrefixes.any(uri.startsWith)) {
        reporter.atNode(node, _code);
      }
    }

    context.registry
      ..addImportDirective(check)
      ..addExportDirective(check);
  }
}
