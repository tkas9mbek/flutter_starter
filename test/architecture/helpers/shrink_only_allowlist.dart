import 'package:flutter_test/flutter_test.dart';

// No violation outside allowlist, and every entry still names one; violations map an allowlist key to what is printed.
void expectShrinkOnly({
  required String rule,
  required Map<String, String> Function() violations,
  required Map<String, String> allowlist,
}) {
  late Map<String, String> found;

  setUpAll(() => found = violations());

  test(
    '$rule: nothing outside the allowlist',
    () => expect(unlistedViolations(found, allowlist), isEmpty),
  );

  // A fixed entry must leave the list, or a later regression at the same place goes unnoticed.
  test(
    '$rule: every allowlist entry is still a violation',
    () => expect(staleAllowlistEntries(found, allowlist), isEmpty),
  );
}

List<String> unlistedViolations(
  Map<String, String> found,
  Map<String, String> allowlist,
) => found.entries
    .where((entry) => !allowlist.containsKey(entry.key))
    .map((entry) => '${entry.key} — ${entry.value}')
    .toList();

List<String> staleAllowlistEntries(
  Map<String, String> found,
  Map<String, String> allowlist,
) => allowlist.keys.where((key) => !found.containsKey(key)).toList();
