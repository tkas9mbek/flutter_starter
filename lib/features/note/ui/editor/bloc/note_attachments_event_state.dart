part of 'note_attachments_bloc.dart';

@freezed
sealed class NoteAttachmentsEvent with _$NoteAttachmentsEvent {
  const factory NoteAttachmentsEvent.pickRequested(NoteAttachmentKind kind) =
      _PickRequestedNoteAttachmentsEvent;

  const factory NoteAttachmentsEvent.retried(String uploadId) =
      _RetriedNoteAttachmentsEvent;

  const factory NoteAttachmentsEvent.removed(String uploadId) =
      _RemovedNoteAttachmentsEvent;
}

@freezed
sealed class NoteAttachmentUploadStatus with _$NoteAttachmentUploadStatus {
  // [progress] is the sent share of the file, from 0 to 1.
  const factory NoteAttachmentUploadStatus.uploading({
    @Default(0) double progress,
  }) = UploadingNoteAttachmentStatus;

  const factory NoteAttachmentUploadStatus.success(NoteAttachment attachment) =
      SuccessNoteAttachmentStatus;

  const factory NoteAttachmentUploadStatus.failure(AppException exception) =
      FailureNoteAttachmentStatus;

  // The file broke a rule before it was sent, so it never uploads.
  const factory NoteAttachmentUploadStatus.rejected(NoteIssue issue) =
      RejectedNoteAttachmentStatus;
}

@freezed
abstract class NoteAttachmentUpload with _$NoteAttachmentUpload {
  const factory NoteAttachmentUpload({
    required String id,
    required PickedAttachment file,
    required NoteAttachmentUploadStatus status,
  }) = _NoteAttachmentUpload;
}

@freezed
abstract class NoteAttachmentsState with _$NoteAttachmentsState {
  const factory NoteAttachmentsState({
    // The kinds the add menu offers; set once by the picker in use.
    @Default(<NoteAttachmentKind>{}) Set<NoteAttachmentKind> kinds,
    @Default(<NoteAttachmentUpload>[]) List<NoteAttachmentUpload> uploads,
    // Picks so far, so every upload gets its own id even after a removal.
    @Default(0) int pickCount,
    // The picker itself failed; cleared when the next pick starts.
    AppException? pickException,
  }) = _NoteAttachmentsState;

  const NoteAttachmentsState._();

  // An upload is still running; the note cannot be saved yet.
  bool get isBusy =>
      uploads.any((upload) => upload.status is UploadingNoteAttachmentStatus);

  // Rejected files never count against the limit.
  bool get canAddMore =>
      uploads
          .where((upload) => upload.status is! RejectedNoteAttachmentStatus)
          .length <
      NoteRules.maxAttachments;

  bool get canPick => canAddMore && !isBusy;

  // What the saved note will hold: only finished uploads.
  List<String> get attachmentIds => uploads
      .map((upload) => upload.status)
      .whereType<SuccessNoteAttachmentStatus>()
      .map((success) => success.attachment.id)
      .toList();

  NoteAttachmentUpload? findUpload(String id) =>
      uploads.where((upload) => upload.id == id).firstOrNull;

  // Lists [file]; with an [issue] it is rejected and never uploads.
  NoteAttachmentsState withPicked(PickedAttachment file, {NoteIssue? issue}) =>
      copyWith(
        pickCount: pickCount + 1,
        uploads: [
          ...uploads,
          NoteAttachmentUpload(
            id: 'upload-${pickCount + 1}',
            file: file,
            status: switch (issue) {
              final issue? => NoteAttachmentUploadStatus.rejected(issue),
              null => const NoteAttachmentUploadStatus.uploading(),
            },
          ),
        ],
      );

  // A removed upload stays removed when its request finishes.
  NoteAttachmentsState withStatus(
    String id,
    NoteAttachmentUploadStatus status,
  ) => copyWith(
    uploads: uploads
        .map(
          (upload) =>
              upload.id == id ? upload.copyWith(status: status) : upload,
        )
        .toList(),
  );

  // Progress never goes back, even if the client reports a smaller share.
  NoteAttachmentsState withProgress(String id, double progress) {
    final status = findUpload(id)?.status;

    return status is UploadingNoteAttachmentStatus && status.progress < progress
        ? withStatus(
            id,
            NoteAttachmentUploadStatus.uploading(progress: progress),
          )
        : this;
  }

  NoteAttachmentsState without(String id) =>
      copyWith(uploads: uploads.where((upload) => upload.id != id).toList());
}
