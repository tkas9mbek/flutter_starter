import 'package:flutter_test/flutter_test.dart';

import 'profile_mock_models.dart';

void main() => group('User.ageOn', () {
  final user = ProfileMockModels.user.copyWith(birthday: DateTime(1990, 6, 15));

  final cases = <DateTime, int>{
    DateTime(2026, 6, 14): 35,
    DateTime(2026, 6, 15): 36,
    DateTime(2026, 12, 31): 36,
    DateTime(2027, 1, 1): 36,
  };

  for (final MapEntry(key: today, value: age) in cases.entries) {
    test('is $age on $today', () => expect(user.ageOn(today), age));
  }
});
