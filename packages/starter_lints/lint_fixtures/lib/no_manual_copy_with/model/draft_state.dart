// Good: outside ui/**/bloc/ a *State class is not a BLoC state.
class DraftState {
  const DraftState(this.text);

  final String text;

  DraftState copyWith({String? text}) => DraftState(text ?? this.text);
}
