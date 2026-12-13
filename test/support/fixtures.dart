import 'dart:convert';
import 'dart:io';

// Cached per path but re-decoded per call, so each caller gets an independent object that is safe to mutate.
final Map<String, String> _fileCache = <String, String>{};

String _readPath(String path) =>
    _fileCache[path] ??= File(path).readAsStringSync();

dynamic _decode(String path) => jsonDecode(_readPath(path));

// --- Feature-local fixtures: test/features/<feature>/assets/<file> ---

// Prefer fixtureMap / fixtureList for a typed result.
dynamic fixtureJson(String feature, String file) =>
    _decode('test/features/$feature/assets/$file');

Map<String, dynamic> fixtureMap(String feature, String file) =>
    fixtureJson(feature, file) as Map<String, dynamic>;

List<dynamic> fixtureList(String feature, String file) =>
    fixtureJson(feature, file) as List<dynamic>;

// --- Shared fixtures: test/support/assets/<file> ---

// Prefer sharedFixtureMap / sharedFixtureList for a typed result.
dynamic sharedFixtureJson(String file) => _decode('test/support/assets/$file');

Map<String, dynamic> sharedFixtureMap(String file) =>
    sharedFixtureJson(file) as Map<String, dynamic>;

List<dynamic> sharedFixtureList(String file) =>
    sharedFixtureJson(file) as List<dynamic>;
