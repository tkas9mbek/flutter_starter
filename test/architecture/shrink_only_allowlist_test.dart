import 'package:flutter_test/flutter_test.dart';

import 'helpers/shrink_only_allowlist.dart';

void main() {
  const found = {'a.dart → b.dart': 'imports ui/ of b'};

  test(
    'reports a violation missing from the allowlist',
    () => expect(unlistedViolations(found, const {}), [
      'a.dart → b.dart — imports ui/ of b',
    ]),
  );

  test(
    'accepts a violation that the allowlist names',
    () => expect(
      unlistedViolations(found, const {'a.dart → b.dart': 'why'}),
      isEmpty,
    ),
  );

  test(
    'reports an allowlist entry that no longer matches a violation',
    () => expect(
      staleAllowlistEntries(found, const {'c.dart → d.dart': 'why'}),
      ['c.dart → d.dart'],
    ),
  );

  test(
    'keeps an allowlist entry that still matches a violation',
    () => expect(
      staleAllowlistEntries(found, const {'a.dart → b.dart': 'why'}),
      isEmpty,
    ),
  );
}
