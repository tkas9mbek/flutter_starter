import 'package:starter/features/note/model/link_preview.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_attachment.dart';

import '../../../support/fixtures.dart';

abstract final class NoteMockModels {
  static Map<String, dynamic> get rawTask =>
      fixtureMap('note', 'note_task.json');

  static Map<String, dynamic> get rawEvent =>
      fixtureMap('note', 'note_event.json');

  static Map<String, dynamic> get rawMemory =>
      fixtureMap('note', 'note_memory.json');

  static Map<String, dynamic> get rawChecklist =>
      fixtureMap('note', 'note_checklist.json');

  static Map<String, dynamic> get rawLink =>
      fixtureMap('note', 'note_link.json');

  // A kind this app version does not know yet.
  static Map<String, dynamic> get rawUnknown =>
      fixtureMap('note', 'note_unknown_kind.json');

  // Page 1 of 2: the six notes below, in the order of [all].
  static Map<String, dynamic> get rawNotesPage =>
      fixtureMap('note', 'notes_page.json');

  static Map<String, dynamic> get rawLinkPreview =>
      fixtureMap('note', 'link_preview.json');

  static LinkPreview get linkPreview => LinkPreview.fromJson(rawLinkPreview);

  // A 2 MB photo, as the upload endpoint returns it.
  static Map<String, dynamic> get rawAttachment =>
      fixtureMap('note', 'attachment.json');

  static NoteAttachment get attachment =>
      NoteAttachment.fromJson(rawAttachment);

  // Open, due 2025-01-20.
  static TaskNote get task => Note.fromJson(rawTask) as TaskNote;

  static EventNote get event => Note.fromJson(rawEvent) as EventNote;

  // One video attachment.
  static MemoryNote get memory => Note.fromJson(rawMemory) as MemoryNote;

  // Two of four items done.
  static ChecklistNote get checklist =>
      Note.fromJson(rawChecklist) as ChecklistNote;

  static LinkNote get link => Note.fromJson(rawLink) as LinkNote;

  static UnknownNote get unknown => Note.fromJson(rawUnknown) as UnknownNote;

  // One note of every kind, then the unknown one.
  static List<Note> get all => [task, event, memory, checklist, link, unknown];
}
