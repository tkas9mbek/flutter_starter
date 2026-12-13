// ignore_for_file: no_manual_copy_with — proves a reason after the rule name keeps the file-level ignore working

class IgnoredState {
  const IgnoredState(this.count);

  final int count;

  IgnoredState copyWith({int? count}) => IgnoredState(count ?? this.count);
}
