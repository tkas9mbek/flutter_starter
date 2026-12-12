import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:starter/features/note/domain/note_repository.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_create_request.dart';
import 'package:starter/features/note/model/note_issue.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';

part 'note_editor_bloc.freezed.dart';
part 'note_editor_event_state.dart';

class NoteEditorBloc extends Bloc<NoteEditorEvent, NoteEditorState> {
  NoteEditorBloc(this._repository) : super(const NoteEditorState.initial()) {
    on<_SubmittedNoteEditorEvent>(_onSubmitted, transformer: droppable());
  }

  final NoteRepository _repository;

  // Loading comes first even for a request that fails the rules, so the same
  // issues twice in a row still reach the listener as a new state.
  Future<void> _onSubmitted(
    _SubmittedNoteEditorEvent event,
    Emitter<NoteEditorState> emit,
  ) async {
    emit(const NoteEditorState.loading());

    final issues = event.request.issues;
    if (issues.isNotEmpty) {
      return emit(NoteEditorState.invalid(issues));
    }

    try {
      final note = await _repository.createNote(event.request);

      return emit(NoteEditorState.success(note));
    } on AppException catch (e) {
      return emit(NoteEditorState.failure(e));
    }
  }
}
