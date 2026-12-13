part of 'note_details_bloc.dart';

@freezed
sealed class NoteDetailsEvent with _$NoteDetailsEvent {
  const factory NoteDetailsEvent.opened(Note note) = _OpenedNoteDetailsEvent;

  const factory NoteDetailsEvent.completionChanged(
    String noteId, {
    required bool isDone,
  }) = _CompletionChangedNoteDetailsEvent;

  const factory NoteDetailsEvent.checklistItemToggled(
    String noteId,
    String itemId, {
    required bool isDone,
  }) = _ChecklistItemToggledNoteDetailsEvent;

  const factory NoteDetailsEvent.previewRefreshed(String noteId) =
      _PreviewRefreshedNoteDetailsEvent;

  const factory NoteDetailsEvent.deleted(String noteId) =
      _DeletedNoteDetailsEvent;
}

@freezed
sealed class NoteDetailsStatus with _$NoteDetailsStatus {
  const factory NoteDetailsStatus.idle() = IdleNoteDetailsStatus;

  // A null action means a checklist item is being toggled.
  const factory NoteDetailsStatus.working({NoteAction? action}) =
      WorkingNoteDetailsStatus;

  const factory NoteDetailsStatus.deleted() = DeletedNoteDetailsStatus;

  const factory NoteDetailsStatus.failure(AppException exception) =
      FailureNoteDetailsStatus;
}

// The note outlives every status change, so a failed action keeps showing it.
@freezed
abstract class NoteDetailsState with _$NoteDetailsState {
  const factory NoteDetailsState({
    @Default(NoteDetailsStatus.idle()) NoteDetailsStatus status,
    Note? note,
  }) = _NoteDetailsState;

  const NoteDetailsState._();

  bool get isWorking => status is WorkingNoteDetailsStatus;

  bool isRunning(NoteAction action) =>
      status == NoteDetailsStatus.working(action: action);
}
