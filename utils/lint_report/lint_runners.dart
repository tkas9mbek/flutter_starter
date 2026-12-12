import 'dart:convert';
import 'dart:io';

/// Infos and warnings never stop the run itself; the report counts them.
const customLintArgs = [
  'run',
  'custom_lint',
  '--no-fatal-infos',
  '--no-fatal-warnings',
  '--format',
  'json',
];

const flutterAnalyzeArgs = [
  'analyze',
  '--no-pub',
  '--no-fatal-infos',
  '--no-fatal-warnings',
];

/// Where the starter_lints rule classes declare their `name: '<rule>'`.
const starterLintsSources = 'packages/starter_lints/lib/src/lints';

/// custom_lint from the repo root, with the SDK running this tool.
Future<(int, String)> runCustomLint() =>
    _run(Platform.resolvedExecutable, customLintArgs);

/// `flutter analyze` from the repo root: every workspace package, with the
/// root exclusions.
Future<(int, String)> runFlutterAnalyze() =>
    _run(_flutterExecutable(), flutterAnalyzeArgs);

/// The starter_lints rule names, so copies the analyzer plugin may print
/// stay out of the flutter section.
Set<String> readStarterRuleNames() {
  final folder = Directory(starterLintsSources);

  if (!folder.existsSync()) {
    return {};
  }

  final name = RegExp(r"\bname: '(\w+)'");

  return folder
      .listSync(recursive: true)
      .whereType<File>()
      .expand((file) => name.allMatches(file.readAsStringSync()))
      .map((match) => match[1]!)
      .toSet();
}

/// The exit code and stdout; stderr (progress, crashes) streams through.
Future<(int, String)> _run(String executable, List<String> args) async {
  final process = await Process.start(executable, args);
  final output = process.stdout.transform(utf8.decoder).join();
  await stderr.addStream(process.stderr);

  return (await process.exitCode, await output);
}

/// The `flutter` of the SDK whose Dart runs this tool
/// (`<flutter>/bin/cache/dart-sdk/bin/dart`), else the one on PATH.
String _flutterExecutable() {
  final bin = File(Platform.resolvedExecutable).parent.parent.parent.parent;
  final flutter = File(
    '${bin.path}/${Platform.isWindows ? 'flutter.bat' : 'flutter'}',
  );

  return flutter.existsSync() ? flutter.path : 'flutter';
}
