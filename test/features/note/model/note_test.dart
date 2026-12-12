import 'package:flutter_test/flutter_test.dart';
import 'package:starter/features/note/model/checklist_item.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_action.dart';
import 'package:starter/features/note/model/note_attachment_kind.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter/features/note/model/picked_attachment.dart';

import 'note_mock_models.dart';

void main() {
  // Standalone (#1): union and enum defaults that no data source test reaches.
  group('fromJson defaults', () {
    test('an unknown kind becomes UnknownNote and keeps the shared fields', () {
      final note = Note.fromJson(NoteMockModels.rawUnknown);

      expect(note, isA<UnknownNote>());
      expect(note.id, '6');
      expect(note.title, 'Voice memo');
      expect(note.createdAt, DateTime(2025, 1, 15, 19, 45));
      expect(note.kind, isNull);
    });

    test('a missing due date is null', () {
      final note = Note.fromJson(NoteMockModels.rawTask..remove('dueDate'));

      expect((note as TaskNote).dueDate, isNull);
    });

    test('a missing preview is null', () {
      final note = Note.fromJson(NoteMockModels.rawLink..remove('preview'));

      expect((note as LinkNote).preview, isNull);
    });

    test('an unknown attachment kind becomes NoteAttachmentKind.unknown', () {
      final raw = NoteMockModels.rawMemory;
      ((raw['attachments'] as List<dynamic>).single
              as Map<String, dynamic>)['kind'] =
          'audio';

      final note = Note.fromJson(raw) as MemoryNote;

      expect(note.attachments.single.kind, NoteAttachmentKind.unknown);
    });

    test(
      'each fixture keeps its kind',
      () => expect(NoteMockModels.all.map((note) => note.kind), [
        NoteKind.task,
        NoteKind.event,
        NoteKind.memory,
        NoteKind.checklist,
        NoteKind.link,
        null,
      ]),
    );
  });

  group('Note.actions', () {
    final table = <String, (Note, Set<NoteAction>)>{
      'open task': (
        NoteMockModels.task,
        {NoteAction.complete, NoteAction.delete},
      ),
      'done task': (
        NoteMockModels.task.copyWith(isDone: true),
        {NoteAction.reopen, NoteAction.delete},
      ),
      'link': (
        NoteMockModels.link,
        {NoteAction.refreshPreview, NoteAction.delete},
      ),
      'event': (NoteMockModels.event, {NoteAction.delete}),
      'memory': (NoteMockModels.memory, {NoteAction.delete}),
      'checklist': (NoteMockModels.checklist, {NoteAction.delete}),
      'unknown': (NoteMockModels.unknown, <NoteAction>{}),
    };

    table.forEach(
      (name, row) =>
          test('$name → ${row.$2}', () => expect(row.$1.actions, row.$2)),
    );
  });

  group('TaskNote.isOverdue', () {
    final now = DateTime(2025, 1, 20, 15, 30);
    final task = NoteMockModels.task;
    final table = <String, (TaskNote, bool)>{
      'due yesterday': (task.copyWith(dueDate: DateTime(2025, 1, 19)), true),
      'due today': (task.copyWith(dueDate: DateTime(2025, 1, 20)), false),
      'done': (
        task.copyWith(dueDate: DateTime(2025, 1, 19), isDone: true),
        false,
      ),
      'no due date': (task.copyWith(dueDate: null), false),
    };

    table.forEach(
      (name, row) => test(
        '$name → ${row.$2}',
        () => expect(row.$1.isOverdue(now), row.$2),
      ),
    );
  });

  group('ChecklistNote.progress', () {
    ChecklistItem item(String id, {required bool isDone}) =>
        ChecklistItem(id: id, text: 'Item $id', isDone: isDone);

    final checklist = NoteMockModels.checklist;
    final table = <String, (ChecklistNote, double)>{
      'no items': (checklist.copyWith(items: []), 0),
      '2 of 4 done': (checklist, 0.5),
      'all done': (
        checklist.copyWith(
          items: [item('1', isDone: true), item('2', isDone: true)],
        ),
        1,
      ),
    };

    table.forEach(
      (name, row) =>
          test('$name → ${row.$2}', () => expect(row.$1.progress, row.$2)),
    );

    test(
      'doneCount counts the checked items',
      () => expect(checklist.doneCount, 2),
    );
  });

  group('PickedAttachment.exceedsLimit', () {
    PickedAttachment picked(int sizeBytes) => PickedAttachment(
      path: '/tmp/beach.jpg',
      name: 'beach.jpg',
      kind: NoteAttachmentKind.photo,
      sizeBytes: sizeBytes,
    );

    test(
      'a file of exactly maxBytes fits',
      () => expect(
        picked(NoteAttachmentKind.photo.maxBytes).exceedsLimit,
        isFalse,
      ),
    );

    test(
      'one byte more does not',
      () => expect(
        picked(NoteAttachmentKind.photo.maxBytes + 1).exceedsLimit,
        isTrue,
      ),
    );
  });
}
