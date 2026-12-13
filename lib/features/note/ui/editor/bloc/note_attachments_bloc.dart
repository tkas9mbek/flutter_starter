import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:starter/features/note/domain/note_repository.dart';
import 'package:starter/features/note/model/note_attachment.dart';
import 'package:starter/features/note/model/note_attachment_kind.dart';
import 'package:starter/features/note/model/note_attachment_strategy.dart';
import 'package:starter/features/note/model/note_issue.dart';
import 'package:starter/features/note/model/note_rules.dart';
import 'package:starter/features/note/model/picked_attachment.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';

part 'note_attachments_bloc.freezed.dart';
part 'note_attachments_event_state.dart';

class NoteAttachmentsBloc
    extends Bloc<NoteAttachmentsEvent, NoteAttachmentsState> {
  NoteAttachmentsBloc(this._repository)
    : super(NoteAttachmentsState(kinds: _repository.attachmentKinds)) {
    on<_PickRequestedNoteAttachmentsEvent>(
      _onPickRequested,
      transformer: droppable(),
    );
    // Not droppable: retries of different rows run side by side; the failed-status check stops a double retry.
    on<_RetriedNoteAttachmentsEvent>(_onRetried);
    on<_RemovedNoteAttachmentsEvent>(_onRemoved);
  }

  final NoteRepository _repository;

  // Droppable until the upload ends: a second tap opens no second picker and sends no second file.
  Future<void> _onPickRequested(
    _PickRequestedNoteAttachmentsEvent event,
    Emitter<NoteAttachmentsState> emit,
  ) async {
    if (!state.canPick) {
      return;
    }
    if (state.pickException != null) {
      emit(state.copyWith(pickException: null));
    }

    final PickedAttachment? file;
    try {
      file = await _repository.pickAttachment(event.kind);
    } on AppException catch (e) {
      return emit(state.copyWith(pickException: e));
    }
    if (file == null) {
      return;
    }

    final issue = NoteAttachmentStrategy.from(file.kind).check(file);
    final picked = state.withPicked(file, issue: issue);
    if (issue != null) {
      return emit(picked);
    }

    emit(picked);

    return _upload(picked.uploads.last, emit);
  }

  Future<void> _onRetried(
    _RetriedNoteAttachmentsEvent event,
    Emitter<NoteAttachmentsState> emit,
  ) async {
    final upload = state.findUpload(event.uploadId);
    if (upload == null || upload.status is! FailureNoteAttachmentStatus) {
      return;
    }

    emit(
      state.withStatus(upload.id, const NoteAttachmentUploadStatus.uploading()),
    );

    await _upload(upload, emit);
  }

  void _onRemoved(
    _RemovedNoteAttachmentsEvent event,
    Emitter<NoteAttachmentsState> emit,
  ) => emit(state.without(event.uploadId));

  Future<void> _upload(
    NoteAttachmentUpload upload,
    Emitter<NoteAttachmentsState> emit,
  ) async {
    try {
      final attachment = await _repository.uploadAttachment(
        upload.file,
        onProgress: (progress) {
          if (!emit.isDone) {
            emit(state.withProgress(upload.id, progress));
          }
        },
      );

      return emit(
        state.withStatus(
          upload.id,
          NoteAttachmentUploadStatus.success(attachment),
        ),
      );
    } on AppException catch (e) {
      return emit(
        state.withStatus(upload.id, NoteAttachmentUploadStatus.failure(e)),
      );
    }
  }
}
