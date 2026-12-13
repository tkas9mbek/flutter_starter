import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:starter/features/note/domain/note_repository.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_action.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';

part 'note_details_bloc.freezed.dart';
part 'note_details_event_state.dart';

class NoteDetailsBloc extends Bloc<NoteDetailsEvent, NoteDetailsState> {
  NoteDetailsBloc(this._repository) : super(const NoteDetailsState()) {
    on<_OpenedNoteDetailsEvent>(_onOpened);
    on<_CompletionChangedNoteDetailsEvent>(
      _onCompletionChanged,
      transformer: droppable(),
    );
    on<_ChecklistItemToggledNoteDetailsEvent>(
      _onChecklistItemToggled,
      transformer: droppable(),
    );
    on<_PreviewRefreshedNoteDetailsEvent>(
      _onPreviewRefreshed,
      transformer: droppable(),
    );
    on<_DeletedNoteDetailsEvent>(_onDeleted, transformer: droppable());
  }

  final NoteRepository _repository;

  void _onOpened(
    _OpenedNoteDetailsEvent event,
    Emitter<NoteDetailsState> emit,
  ) => emit(NoteDetailsState(note: event.note));

  Future<void> _onCompletionChanged(
    _CompletionChangedNoteDetailsEvent event,
    Emitter<NoteDetailsState> emit,
  ) => _change(
    emit,
    action: event.isDone ? NoteAction.complete : NoteAction.reopen,
    change: () => _repository.setTaskDone(event.noteId, isDone: event.isDone),
  );

  Future<void> _onChecklistItemToggled(
    _ChecklistItemToggledNoteDetailsEvent event,
    Emitter<NoteDetailsState> emit,
  ) => _change(
    emit,
    change: () => _repository.setChecklistItemDone(
      event.noteId,
      event.itemId,
      isDone: event.isDone,
    ),
  );

  // The preview is a cached read, so the note itself is not saved again.
  Future<void> _onPreviewRefreshed(
    _PreviewRefreshedNoteDetailsEvent event,
    Emitter<NoteDetailsState> emit,
  ) async {
    if (state.note case final LinkNote link when link.id == event.noteId) {
      return _change(
        emit,
        action: NoteAction.refreshPreview,
        change: () async => link.copyWith(
          preview: await _repository.refreshLinkPreview(link.url),
        ),
      );
    }
  }

  Future<void> _onDeleted(
    _DeletedNoteDetailsEvent event,
    Emitter<NoteDetailsState> emit,
  ) async {
    emit(
      state.copyWith(
        status: const NoteDetailsStatus.working(action: NoteAction.delete),
      ),
    );

    try {
      await _repository.deleteNote(event.noteId);

      return emit(state.copyWith(status: const NoteDetailsStatus.deleted()));
    } on AppException catch (e) {
      return emit(state.copyWith(status: NoteDetailsStatus.failure(e)));
    }
  }

  // Every action that returns the changed note ends here.
  Future<void> _change(
    Emitter<NoteDetailsState> emit, {
    required Future<Note> Function() change,
    NoteAction? action,
  }) async {
    emit(state.copyWith(status: NoteDetailsStatus.working(action: action)));

    try {
      final changedNote = await change();

      return emit(NoteDetailsState(note: changedNote));
    } on AppException catch (e) {
      return emit(state.copyWith(status: NoteDetailsStatus.failure(e)));
    }
  }
}
