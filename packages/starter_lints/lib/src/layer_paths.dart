final _ignoreForFile = RegExp(
  r'//\s*ignore_for_file\s*:(.+)$',
  multiLine: true,
);
final _code = RegExp(r'^[\w=]+');

/// Folders of [path] below its last `lib/` (`a/ui/screen` for `…/lib/a/ui/screen/x.dart`); null outside `lib/`.
List<String>? libFolders(String path) {
  final lib = path.lastIndexOf('/lib/');

  if (lib < 0) {
    return null;
  }

  return path.substring(lib + '/lib/'.length).split('/')..removeLast();
}

/// Folders of [path] below its last `lib/`, or else below its last `test/`; null outside both.
/// Rules scope by these folders, never by the whole path, so a checkout under a directory named `data` or `theme`
/// does not change what they see.
List<String>? sourceFolders(String path) {
  final folders = libFolders(path);

  if (folders != null) {
    return folders;
  }

  final test = path.lastIndexOf('/test/');

  if (test < 0) {
    return null;
  }

  return path.substring(test + '/test/'.length).split('/')..removeLast();
}

/// A mock or fake twin: under a `mock` folder in `lib/` or in a `mock_*`/`fake_*` file.
bool isTwinFile(String path) {
  final name = path.split('/').last;

  return (libFolders(path)?.contains('mock') ?? false) ||
      name.startsWith('mock_') ||
      name.startsWith('fake_');
}

bool isGeneratedOrTest(String path) =>
    path.endsWith('.g.dart') ||
    path.endsWith('.freezed.dart') ||
    path.endsWith('.gr.dart') ||
    path.endsWith('.config.dart') ||
    path.endsWith('_test.dart');

/// Whether [source] has `// ignore_for_file:` naming [rule] or `type=lint`. custom_lint 0.8 reads
/// `// ignore_for_file: rule — reason` as the code `rule — reason`, so it never matches; codes are read up
/// to the first one followed by other text, and the rest is the reason (it may hold commas).
bool isIgnoredForFile(String source, String rule) {
  for (final match in _ignoreForFile.allMatches(source)) {
    final codes = _ignoredCodes(match.group(1)!);

    if (codes.contains(rule) || codes.contains('type=lint')) {
      return true;
    }
  }

  return false;
}

List<String> _ignoredCodes(String comment) {
  final codes = <String>[];

  for (final chunk in comment.split(',')) {
    final trimmed = chunk.trim();
    final code = _code.firstMatch(trimmed)?.group(0);

    if (code == null) {
      break;
    }

    codes.add(code);

    if (code.length != trimmed.length) {
      break;
    }
  }

  return codes;
}
