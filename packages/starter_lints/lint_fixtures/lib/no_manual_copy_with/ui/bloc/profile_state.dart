class ProfileState {
  const ProfileState(this.name);

  final String name;

  // expect_lint: no_manual_copy_with
  ProfileState copyWith({String? name}) => ProfileState(name ?? this.name);
}
