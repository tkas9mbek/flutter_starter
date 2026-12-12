part of 'note_editor_bloc.dart';

@freezed
sealed class NoteEditorEvent with _$NoteEditorEvent {
  const factory NoteEditorEvent.submitted(NoteCreateRequest request) =
      _SubmittedNoteEditorEvent;
}

@freezed
sealed class NoteEditorState with _$NoteEditorState {
  const NoteEditorState._();

  const factory NoteEditorState.initial() = InitialNoteEditorState;

  const factory NoteEditorState.loading() = LoadingNoteEditorState;

  // The domain rules rejected the request; nothing was sent.
  const factory NoteEditorState.invalid(List<NoteIssue> issues) =
      InvalidNoteEditorState;

  const factory NoteEditorState.success(Note note) = SuccessNoteEditorState;

  const factory NoteEditorState.failure(AppException exception) =
      FailureNoteEditorState;

  bool get isLoading => this is LoadingNoteEditorState;
}
