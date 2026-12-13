// ignore_for_file: class_size_warning — a twin mirrors every NoteDataSource method

import 'package:starter/features/note/data/mock/mock_note_scenarios.dart';
import 'package:starter/features/note/domain/note_data_source.dart';
import 'package:starter/features/note/model/checklist_item.dart';
import 'package:starter/features/note/model/link_preview.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_attachment.dart';
import 'package:starter/features/note/model/note_create_request.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter/features/note/model/picked_attachment.dart';
import 'package:starter_toolkit/data/mock/mock_network_behavior.dart';
import 'package:starter_toolkit/data/model/paginated_list_items.dart';

class MockNoteDataSource implements NoteDataSource {
  MockNoteDataSource(this._network) : _notes = MockNoteScenarios.seed();

  final MockNetworkBehavior _network;

  // Newest first, like the backend's feed.
  final List<Note> _notes;
  int _createdCount = 0;

  // Uploaded but maybe not yet attached to a note, by id.
  final _uploads = <String, NoteAttachment>{};

  @override
  Future<PaginatedListItems<Note>> getNotes({
    required int page,
    String query = '',
    NoteKind? kind,
  }) async {
    await _network.simulate();

    if (query != MockNoteScenarios.brokenSecondPageQuery) {
      return _page(_notes.where(_matching(query, kind)).toList(), page);
    }

    return page == 1
        ? _page(_notes, page)
        : throw MockNoteScenarios.pageUnavailable();
  }

  @override
  Future<Note> createNote(NoteCreateRequest request) async {
    await _network.simulate();

    final attachments = _attachmentsOf(request, _uploads);
    _createdCount++;
    final note = _noteFrom(
      request,
      id: 'note-$_createdCount',
      createdAt: DateTime.now(),
      attachments: attachments,
    );
    _notes.insert(0, note);

    return note;
  }

  @override
  Future<Note> setTaskDone(String id, {required bool isDone}) async {
    await _network.simulate();

    final index = _indexOf(id);
    if (_notes[index] case final TaskNote task) {
      return _notes[index] = task.copyWith(isDone: isDone);
    }

    throw MockNoteScenarios.actionNotAllowed();
  }

  @override
  Future<Note> setChecklistItemDone(
    String id,
    String itemId, {
    required bool isDone,
  }) async {
    await _network.simulate();

    final index = _indexOf(id);
    if (_notes[index] case final ChecklistNote checklist) {
      return _notes[index] = _withItemDone(checklist, itemId, isDone: isDone);
    }

    throw MockNoteScenarios.actionNotAllowed();
  }

  @override
  Future<void> deleteNote(String id) async {
    await _network.simulate();

    _notes.removeAt(_indexOf(id));
  }

  @override
  Future<LinkPreview> getLinkPreview(String url) async {
    await _network.simulate();

    final preview = MockNoteScenarios.previewFor(url);
    if (preview == null || url == MockNoteScenarios.unreachableUrl) {
      throw MockNoteScenarios.linkUnreachable();
    }

    return preview;
  }

  @override
  Future<NoteAttachment> uploadAttachment(
    PickedAttachment file, {
    void Function(double progress)? onProgress,
  }) async {
    await _network.simulate();

    for (final progress in MockNoteScenarios.uploadProgressSteps) {
      await _network.delay();
      onProgress?.call(progress);
    }
    if (file.name == MockNoteScenarios.rejectedByServerFileName) {
      throw MockNoteScenarios.attachmentTooLarge();
    }

    final attachment = MockNoteScenarios.uploaded(
      file,
      id: 'attachment-${_uploads.length + 1}',
    );

    return _uploads[attachment.id] = attachment;
  }

  int _indexOf(String id) {
    final index = _notes.indexWhere((note) => note.id == id);

    return index == -1 ? throw MockNoteScenarios.noteNotFound() : index;
  }
}

// The stored attachments a memory request names; an unknown id fails like
// the backend would.
List<NoteAttachment> _attachmentsOf(
  NoteCreateRequest request,
  Map<String, NoteAttachment> uploads,
) {
  if (request case MemoryNoteCreateRequest(:final attachmentIds)) {
    return attachmentIds
        .map(
          (id) => uploads[id] ?? (throw MockNoteScenarios.attachmentNotFound()),
        )
        .toList();
  }

  return const [];
}

bool Function(Note note) _matching(String query, NoteKind? kind) {
  final normalized = query.toLowerCase();

  return (note) =>
      (kind == null || note.kind == kind) &&
      (note.title.toLowerCase().contains(normalized) ||
          note.text.toLowerCase().contains(normalized));
}

ChecklistNote _withItemDone(
  ChecklistNote checklist,
  String itemId, {
  required bool isDone,
}) {
  if (!checklist.items.any((item) => item.id == itemId)) {
    throw MockNoteScenarios.itemNotFound();
  }

  return checklist.copyWith(
    items: checklist.items
        .map((item) => item.id == itemId ? item.copyWith(isDone: isDone) : item)
        .toList(),
  );
}

PaginatedListItems<Note> _page(List<Note> notes, int page) {
  const pageSize = MockNoteScenarios.pageSize;

  return PaginatedListItems(
    pageLimit: pageSize,
    countItems: notes.length,
    countPages: (notes.length / pageSize).ceil(),
    elements: notes.skip((page - 1) * pageSize).take(pageSize).toList(),
  );
}

// What the backend stores for a request: the variant plus id and timestamps.
Note _noteFrom(
  NoteCreateRequest request, {
  required String id,
  required DateTime createdAt,
  required List<NoteAttachment> attachments,
}) => switch (request) {
  TaskNoteCreateRequest(:final title, :final text, :final dueDate) => Note.task(
    id: id,
    title: title,
    text: text,
    createdAt: createdAt,
    dueDate: dueDate,
  ),
  EventNoteCreateRequest(
    :final title,
    :final text,
    :final startsAt,
    :final endsAt,
    :final location,
  ) =>
    Note.event(
      id: id,
      title: title,
      text: text,
      createdAt: createdAt,
      startsAt: startsAt,
      endsAt: endsAt,
      location: location,
    ),
  MemoryNoteCreateRequest(:final title, :final text, :final happenedOn) =>
    Note.memory(
      id: id,
      title: title,
      text: text,
      createdAt: createdAt,
      happenedOn: happenedOn,
      attachments: attachments,
    ),
  ChecklistNoteCreateRequest(:final title, :final text, :final items) =>
    Note.checklist(
      id: id,
      title: title,
      text: text,
      createdAt: createdAt,
      items: items
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .indexed
          .map((entry) => ChecklistItem(id: '$id-${entry.$1}', text: entry.$2))
          .toList(),
    ),
  LinkNoteCreateRequest(:final title, :final text, :final url) => Note.link(
    id: id,
    title: title,
    text: text,
    createdAt: createdAt,
    url: url.trim(),
    preview: MockNoteScenarios.previewFor(url.trim()),
  ),
};
