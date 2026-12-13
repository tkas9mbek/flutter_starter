import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';

part 'user.g.dart';

@Freezed(fromJson: true, toJson: true)
abstract class User with _$User {
  const factory User({
    required String id,
    required String name,
    required String phone,
    required DateTime birthday,
  }) = _User;

  const User._();

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  int ageOn(DateTime today) {
    final yearsSinceBirth = today.year - birthday.year;
    final beforeBirthday =
        today.month < birthday.month ||
        (today.month == birthday.month && today.day < birthday.day);

    return beforeBirthday ? yearsSinceBirth - 1 : yearsSinceBirth;
  }
}
