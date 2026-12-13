import 'dart:io';

import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

// Writes the mapper and its decorator from AppException's @ExceptionUiConfig subclasses; rerun after changing them.
Future<void> main() async {
  print('🔍 Analyzing AppException...');

  const exceptionFilePath =
      'packages/starter_toolkit/lib/data/exceptions/app_exception.dart';

  final exceptions = await ExceptionAnalyzer.analyze(exceptionFilePath);
  print('✅ Found ${exceptions.length} exception classes');

  print('📝 Generating mapper code...');

  final generator = ExceptionUiMapperGenerator(exceptions);

  await generator.writeToFiles(
    mapperFilePath:
        'packages/starter_uikit/lib/utils/mappers/exception_ui_mapper.dart',
    decoratorFilePath:
        'packages/starter_uikit/lib/utils/mappers/exception_ui_mapper_decorator.dart',
  );

  print('✅ Code generation complete!');
  print('');
  print("Don't forget to run:");
  print('  dart format .');
  print(
    '  fvm flutter pub run build_runner build --delete-conflicting-outputs',
  );
}

// One `AppException` subclass with its fields and UI config.
class ParsedException {
  ParsedException({
    required this.className,
    required this.fields,
    required this.config,
    required this.canRetry,
  });

  final String className;
  final List<ExceptionField> fields;
  final ExceptionUiConfigData config;

  // As Dart source: a literal, or an expression that asks the exception itself.
  final String canRetry;

  String get mapperMethodName => 'map${className.replaceAll('Exception', '')}';
}

class ExceptionField {
  ExceptionField({required this.name, required this.type});

  final String name;
  final String type;
}

class ExceptionUiConfigData {
  ExceptionUiConfigData({
    required this.descriptionKey,
    this.titleKey,
    this.snackbarKey,
  });

  final String? titleKey;
  final String descriptionKey;
  final String? snackbarKey;
}

// Collects the `AppException` subclasses annotated with `@ExceptionUiConfig`.
class ExceptionAnalyzer extends SimpleAstVisitor<void> {
  final List<ParsedException> exceptions = [];

  static Future<List<ParsedException>> analyze(String filePath) async {
    final parseResult = parseFile(
      path: filePath,
      featureSet: FeatureSet.latestLanguageVersion(),
    );

    if (parseResult.errors.isNotEmpty) {
      throw Exception(
        'Parse errors in $filePath:\n${parseResult.errors.join('\n')}',
      );
    }

    final visitor = ExceptionAnalyzer();
    parseResult.unit.visitChildren(visitor);

    return visitor.exceptions;
  }

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final extendsClause = node.extendsClause;

    if (extendsClause != null &&
        extendsClause.superclass.name.lexeme == 'AppException') {
      _parseExceptionClass(node);
    }
  }

  void _parseExceptionClass(ClassDeclaration classNode) {
    final config = _parseAnnotation(classNode);

    if (config == null) {
      return;
    }

    final className = classNode.name.lexeme;
    final fields = [
      for (final member in classNode.members)
        if (member is FieldDeclaration)
          for (final variable in member.fields.variables)
            ExceptionField(
              name: variable.name.lexeme,
              type: member.fields.type?.toSource() ?? 'dynamic',
            ),
    ];

    exceptions.add(
      ParsedException(
        className: className,
        fields: fields,
        config: config,
        canRetry: _parseCanRetry(classNode, fields),
      ),
    );
  }

  // A literal getter is copied; any other is asked at runtime on an exception rebuilt from the mapper's arguments.
  String _parseCanRetry(
    ClassDeclaration classNode,
    List<ExceptionField> fields,
  ) {
    final getter = classNode.members
        .whereType<MethodDeclaration>()
        .where((member) => member.isGetter && member.name.lexeme == 'canRetry')
        .firstOrNull;

    if (getter == null) {
      return 'true';
    }

    final body = getter.body;

    if (body is ExpressionFunctionBody && body.expression is BooleanLiteral) {
      return (body.expression as BooleanLiteral).value.toString();
    }

    return '${_rebuildExpression(classNode, fields)}.canRetry';
  }

  String _rebuildExpression(
    ClassDeclaration classNode,
    List<ExceptionField> fields,
  ) {
    final className = classNode.name.lexeme;
    final constructor = classNode.members
        .whereType<ConstructorDeclaration>()
        .where((member) => member.name == null)
        .firstOrNull;

    if (constructor == null) {
      throw Exception('$className needs an unnamed constructor');
    }

    final fieldNames = fields.map((field) => field.name).toSet();
    final arguments = <String>[];

    for (final parameter in constructor.parameters.parameters) {
      final name = parameter.name?.lexeme;

      if (name == null || !fieldNames.contains(name)) {
        throw Exception(
          '$className: constructor parameter $name is not a field, '
          'so the generated mapper cannot rebuild it to read canRetry',
        );
      }

      arguments.add(parameter.isNamed ? '$name: $name' : name);
    }

    return '$className(${arguments.join(', ')})';
  }

  ExceptionUiConfigData? _parseAnnotation(ClassDeclaration classNode) {
    for (final annotation in classNode.metadata) {
      if (annotation.name.toSource() != 'ExceptionUiConfig') {
        continue;
      }

      String? titleKey;
      String? descriptionKey;
      String? snackbarKey;

      for (final argument in annotation.arguments?.arguments ?? []) {
        if (argument is! NamedExpression) {
          continue;
        }

        final value = _extractStringValue(argument.expression);

        switch (argument.name.label.name) {
          case 'titleKey':
            titleKey = value;
          case 'descriptionKey':
            descriptionKey = value;
          case 'snackbarKey':
            snackbarKey = value;
        }
      }

      if (descriptionKey == null) {
        throw Exception(
          'ExceptionUiConfig must have descriptionKey for ${classNode.name.lexeme}',
        );
      }

      return ExceptionUiConfigData(
        titleKey: titleKey,
        descriptionKey: descriptionKey,
        snackbarKey: snackbarKey,
      );
    }

    return null;
  }

  String? _extractStringValue(Expression expression) =>
      expression is SimpleStringLiteral ? expression.value : null;
}

// Writes the mapper methods and decorator delegations between their markers.
class ExceptionUiMapperGenerator {
  ExceptionUiMapperGenerator(this.exceptions);

  final List<ParsedException> exceptions;

  String generateMapperMethods() {
    final buffer = StringBuffer()
      ..writeln('  /// Maps domain exception to UI model')
      ..writeln('  ExceptionUiModel map(AppException exception) {')
      ..writeln('    return switch (exception) {');

    for (final exception in exceptions) {
      if (exception.fields.isEmpty) {
        buffer.writeln(
          '      ${exception.className}() => ${exception.mapperMethodName}(),',
        );
      } else {
        final destructuredFields = exception.fields
            .map((field) => '${field.name}: final ${field.name}')
            .join(', ');
        final fieldNames = exception.fields
            .map((field) => field.name)
            .join(', ');
        buffer.writeln(
          '      ${exception.className}($destructuredFields) => ${exception.mapperMethodName}($fieldNames),',
        );
      }
    }

    buffer
      ..writeln('    };')
      ..writeln('  }')
      ..writeln();

    for (final exception in exceptions) {
      buffer
        ..write(_generateMapMethod(exception))
        ..writeln();
    }

    return buffer.toString();
  }

  String _generateMapMethod(ParsedException exception) {
    final config = exception.config;
    final hasMessage = exception.fields.any((field) => field.name == 'message');
    final fallback = hasMessage ? 'message ?? ' : '';
    final snackbarKey = config.snackbarKey ?? config.descriptionKey;
    final parameters = exception.fields
        .map((field) => '${field.type} ${field.name}')
        .join(', ');

    final buffer = StringBuffer()
      ..writeln('  /// Maps ${exception.className}')
      ..writeln('  @protected')
      ..writeln(
        '  ExceptionUiModel ${exception.mapperMethodName}($parameters) {',
      )
      ..writeln('    return ExceptionUiModel(')
      ..writeln(
        '      description: ${fallback}_localizer.${config.descriptionKey},',
      )
      ..writeln(
        '      snackbarDescription: ${fallback}_localizer.$snackbarKey,',
      );

    if (config.titleKey != null) {
      buffer.writeln('      title: _localizer.${config.titleKey},');
    }

    buffer
      ..writeln('      canRetry: ${exception.canRetry},')
      ..writeln('    );')
      ..writeln('  }');

    return buffer.toString();
  }

  String generateDecoratorDelegations() {
    final buffer = StringBuffer();

    for (final exception in exceptions) {
      final parameters = exception.fields
          .map((field) => '${field.type} ${field.name}')
          .join(', ');
      final fieldNames = exception.fields.map((field) => field.name).join(', ');

      buffer
        ..writeln('  @override')
        ..writeln(
          '  ExceptionUiModel ${exception.mapperMethodName}($parameters) => '
          'wrapped.${exception.mapperMethodName}($fieldNames);',
        )
        ..writeln();
    }

    return buffer.toString();
  }

  Future<void> writeToFiles({
    required String mapperFilePath,
    required String decoratorFilePath,
  }) async {
    await _updateFile(
      File(mapperFilePath),
      startMarker: '  // START GENERATED METHODS',
      endMarker: '  // END GENERATED METHODS',
      content: generateMapperMethods(),
    );

    await _updateFile(
      File(decoratorFilePath),
      startMarker: '  // START GENERATED DELEGATIONS',
      endMarker: '  // END GENERATED DELEGATIONS',
      content: generateDecoratorDelegations(),
    );
  }

  Future<void> _updateFile(
    File file, {
    required String startMarker,
    required String endMarker,
    required String content,
  }) async {
    final lines = await file.readAsLines();
    final buffer = StringBuffer();

    var inGeneratedSection = false;
    var foundStart = false;
    var foundEnd = false;

    for (final line in lines) {
      if (line.contains(startMarker)) {
        inGeneratedSection = true;
        foundStart = true;
        buffer
          ..writeln(line)
          ..write(content);
        continue;
      }

      if (line.contains(endMarker)) {
        inGeneratedSection = false;
        foundEnd = foundStart;
        buffer.writeln(line);
        continue;
      }

      if (!inGeneratedSection) {
        buffer.writeln(line);
      }
    }

    if (!foundStart || !foundEnd) {
      throw Exception(
        'Missing "${startMarker.trim()}" or a following "${endMarker.trim()}" in ${file.path}; nothing was written',
      );
    }

    await file.writeAsString(buffer.toString());
  }
}
