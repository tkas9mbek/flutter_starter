import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Each package's l10n folder, relative to the repo root.
const _l10nFolders = {
  'app': 'lib/l10n',
  'starter_toolkit': 'packages/starter_toolkit/lib/l10n',
  'starter_uikit': 'packages/starter_uikit/lib/l10n',
};

/// `{name}` or `{name, plural, …}`; a `{` right after a plural/select case
/// (`one{`, `=0{`) opens case text, not an argument.
final _argument = RegExp(r'(?<![\w=])\{\s*(\w+)\s*[,}]');

/// Message keys (metadata `@…` entries dropped) mapped to their arguments.
Map<String, Set<String>> _messages(String path) {
  final arb = jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;
  final messages = <String, Set<String>>{};

  for (final MapEntry(:key, :value) in arb.entries) {
    if (!key.startsWith('@') && value is String) {
      messages[key] = _argument
          .allMatches(value)
          .map((match) => match[1]!)
          .toSet();
    }
  }

  return messages;
}

List<String> _missing(Map<String, Object> from, Map<String, Object> other) =>
    from.keys.where((key) => !other.containsKey(key)).toList()..sort();

void main() => _l10nFolders.forEach(
  (package, folder) => group('$package ARB files', () {
    final en = _messages('$folder/intl_en.arb');
    final ru = _messages('$folder/intl_ru.arb');

    test('have the same keys', () {
      expect(_missing(en, ru), isEmpty, reason: 'missing in intl_ru.arb');
      expect(_missing(ru, en), isEmpty, reason: 'missing in intl_en.arb');
    });

    test('have the same placeholders per key', () {
      final differing = en.keys
          .where((key) => ru.containsKey(key) && !_sameSet(en[key]!, ru[key]!))
          .map((key) => '$key: en ${en[key]}, ru ${ru[key]}')
          .toList();

      expect(differing, isEmpty);
    });
  }),
);

bool _sameSet(Set<String> a, Set<String> b) =>
    a.length == b.length && a.containsAll(b);
