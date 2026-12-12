import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_attachment_kind.dart';

part 'note_row_ui_model.freezed.dart';

// What a feed row shows beyond the title, computed once per note. Each
// variant carries only what its trailing widget draws.
@freezed
sealed class NoteRowUiModel with _$NoteRowUiModel {
  const factory NoteRowUiModel.task({
    required bool isDone,
    required bool isOverdue,
    DateTime? dueDate,
  }) = TaskNoteRowUiModel;

  const factory NoteRowUiModel.event({
    required DateTime startsAt,
    required DateTime endsAt,
    String? location,
  }) = EventNoteRowUiModel;

  const factory NoteRowUiModel.memory({
    required int count,
    required bool hasVideo,
  }) = MemoryNoteRowUiModel;

  const factory NoteRowUiModel.checklist({
    required int done,
    required int total,
  }) = ChecklistNoteRowUiModel;

  const factory NoteRowUiModel.link({required String host}) =
      LinkNoteRowUiModel;

  const factory NoteRowUiModel.unknown() = UnknownNoteRowUiModel;

  factory NoteRowUiModel.from(Note note, {required DateTime now}) =>
      switch (note) {
        TaskNote(:final isDone, :final dueDate) => NoteRowUiModel.task(
          isDone: isDone,
          isOverdue: note.isOverdue(now),
          dueDate: dueDate,
        ),
        EventNote(:final startsAt, :final endsAt, :final location) =>
          NoteRowUiModel.event(
            startsAt: startsAt,
            endsAt: endsAt,
            location: location,
          ),
        MemoryNote(:final attachments) => NoteRowUiModel.memory(
          count: attachments.length,
          hasVideo: attachments.any(
            (attachment) => attachment.kind == NoteAttachmentKind.video,
          ),
        ),
        ChecklistNote(:final items) => NoteRowUiModel.checklist(
          done: note.doneCount,
          total: items.length,
        ),
        LinkNote(:final url) => NoteRowUiModel.link(host: _hostOf(url)),
        UnknownNote() => const NoteRowUiModel.unknown(),
      };
}

// A stored URL the app cannot parse is shown as typed rather than dropped.
String _hostOf(String url) {
  final host = Uri.tryParse(url.trim())?.host ?? '';

  return host.isEmpty ? url : host.replaceFirst(RegExp(r'^www\.'), '');
}
