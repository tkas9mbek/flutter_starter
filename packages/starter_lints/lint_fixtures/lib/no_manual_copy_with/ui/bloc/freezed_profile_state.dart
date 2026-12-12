import 'package:freezed_annotation/freezed_annotation.dart';

// Good: a @freezed state, and a non-State class with a copyWith.
@freezed
class FreezedProfileState {
  const FreezedProfileState(this.name);

  final String name;

  FreezedProfileState copyWith({String? name}) =>
      FreezedProfileState(name ?? this.name);
}

class ProfileDraft {
  const ProfileDraft(this.name);

  final String name;

  ProfileDraft copyWith({String? name}) => ProfileDraft(name ?? this.name);
}
