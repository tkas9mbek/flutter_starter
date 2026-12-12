import 'dart:io';

const _featuresPackage = 'package:starter/features/';

final _generated = RegExp(r'\.(g|freezed|gr|config)\.dart$');

// Strings are matched so that comment markers inside them (`'http://…'`) are kept.
final _commentOrString = RegExp(
  r'''//[^\n]*|/\*[\s\S]*?\*/|r?\'\'\'[\s\S]*?\'\'\'|r?"""[\s\S]*?"""|r'[^'\n]*'|r"[^"\n]*"|'(?:\\.|[^'\\\n])*'|"(?:\\.|[^"\\\n])*"''',
);
final _import = RegExp(r'''^import\s+['"]([^'"]+)['"]''', multiLine: true);
final _classHeader = RegExp(
  r'^(?:(?:abstract|sealed|base|final|interface|mixin)\s+)*class\s+(\w+)([^{;]*)',
  multiLine: true,
);
final _extends = RegExp(r'\bextends\s+(\w+)');

/// A class declaration: its name and the text between the name and the body.
class ClassHeader {
  const ClassHeader(this.name, this.clauses);

  final String name;
  final String clauses;

  bool extendsAny(Set<String> names) =>
      names.contains(_extends.firstMatch(clauses)?.group(1));
}

/// One hand-written file under `lib/features/`; [path] is relative to it (`task/ui/list/bloc/tasks_list_bloc.dart`).
class FeatureFile {
  FeatureFile(this.path, String source)
    : code = source.replaceAllMapped(
        _commentOrString,
        (match) => match[0]!.startsWith('/') ? '' : match[0]!,
      );

  final String path;

  /// [path]'s source without comments.
  final String code;

  String get feature => path.split('/').first;

  bool inFolder(String name) => isInFolder(path, name);

  /// Imported `lib/features/` files as feature paths; imports of other packages are left out.
  late final List<String> imports = _import
      .allMatches(code)
      .map((match) => _featurePathOf(match.group(1)!))
      .nonNulls
      .toList();

  late final List<ClassHeader> classes = _classHeader
      .allMatches(code)
      .map((match) => ClassHeader(match.group(1)!, match.group(2)!))
      .toList();

  bool declares(bool Function(ClassHeader header) test) => classes.any(test);

  String? _featurePathOf(String uri) {
    if (uri.startsWith(_featuresPackage)) {
      return uri.substring(_featuresPackage.length);
    }

    if (uri.contains(':')) {
      return null;
    }

    return Uri.parse('file:///$path').resolve(uri).path.substring(1);
  }
}

bool isInFolder(String path, String name) =>
    (path.split('/')..removeLast()).contains(name);

/// Every hand-written file under `lib/features/`, keyed by feature path.
class FeatureScan {
  FeatureScan(Map<String, String> sources)
    : _files = {
        for (final MapEntry(:key, :value) in sources.entries)
          if (!_generated.hasMatch(key)) key: FeatureFile(key, value),
      };

  /// Reads `lib/features/` of the package the tests run in.
  factory FeatureScan.fromDisk() {
    final root = Directory('lib/features').absolute.path;

    return FeatureScan({
      for (final file in Directory(root).listSync(recursive: true))
        if (file is File && file.path.endsWith('.dart'))
          file.path.substring(root.length + 1): file.readAsStringSync(),
    });
  }

  final Map<String, FeatureFile> _files;

  Iterable<FeatureFile> get files => _files.values;

  FeatureFile? fileAt(String path) => _files[path];

  /// Each import edge between feature files: the importing file and the imported feature path.
  Iterable<({FeatureFile importer, String imported})> get importEdges =>
      files.expand(
        (importer) => importer.imports.map(
          (imported) => (importer: importer, imported: imported),
        ),
      );
}
