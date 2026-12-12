import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:starter/features/note/model/checklist_item.dart';
import 'package:starter/features/note/model/link_preview.dart';
import 'package:starter/features/note/model/note_action.dart';
import 'package:starter/features/note/model/note_attachment.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter_toolkit/utils/date/date_time_extension.dart';

part 'note.freezed.dart';

part 'note.g.dart';

// The `kind` field picks the variant; a kind added on the backend later
// becomes `UnknownNote` instead of failing the whole page.
@Freezed(unionKey: 'kind', fallbackUnion: 'unknown')
sealed class Note with _$Note {
  const factory Note.task({
    required String id,
    required String title,
    required DateTime createdAt,
    @Default('') String text,
    @Default(false) bool isDone,
    DateTime? dueDate,
  }) = TaskNote;

  const factory Note.event({
    required String id,
    required String title,
    required DateTime createdAt,
    required DateTime startsAt,
    required DateTime endsAt,
    @Default('') String text,
    String? location,
  }) = EventNote;

  const factory Note.memory({
    required String id,
    required String title,
    required DateTime createdAt,
    required DateTime happenedOn,
    @Default('') String text,
    @Default(<NoteAttachment>[]) List<NoteAttachment> attachments,
  }) = MemoryNote;

  const factory Note.checklist({
    required String id,
    required String title,
    required DateTime createdAt,
    @Default('') String text,
    @Default(<ChecklistItem>[]) List<ChecklistItem> items,
  }) = ChecklistNote;

  const factory Note.link({
    required String id,
    required String title,
    required DateTime createdAt,
    required String url,
    @Default('') String text,
    LinkPreview? preview,
  }) = LinkNote;

  const factory Note.unknown({
    required String id,
    required String title,
    required DateTime createdAt,
    @Default('') String text,
  }) = UnknownNote;

  const Note._();

  factory Note.fromJson(Map<String, dynamic> json) => _$NoteFromJson(json);

  // Null for a kind this app version cannot create.
  NoteKind? get kind => switch (this) {
    TaskNote() => NoteKind.task,
    EventNote() => NoteKind.event,
    MemoryNote() => NoteKind.memory,
    ChecklistNote() => NoteKind.checklist,
    LinkNote() => NoteKind.link,
    UnknownNote() => null,
  };

  Set<NoteAction> get actions => switch (this) {
    TaskNote(isDone: false) => const {NoteAction.complete, NoteAction.delete},
    TaskNote(isDone: true) => const {NoteAction.reopen, NoteAction.delete},
    LinkNote() => const {NoteAction.refreshPreview, NoteAction.delete},
    EventNote() || MemoryNote() || ChecklistNote() => const {NoteAction.delete},
    UnknownNote() => const <NoteAction>{},
  };
}

extension TaskNoteRules on TaskNote {
  // Overdue from the day after the due date, so a task due today is not.
  bool isOverdue(DateTime now) =>
      !isDone && (dueDate?.onlyDay.isBefore(now.onlyDay) ?? false);
}

extension ChecklistNoteRules on ChecklistNote {
  int get doneCount => items.where((item) => item.isDone).length;

  // 0 for an empty list rather than a division by zero.
  double get progress => items.isEmpty ? 0 : doneCount / items.length;
}
