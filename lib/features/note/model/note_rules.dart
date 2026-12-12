import 'package:starter/features/note/model/note_create_request.dart';
import 'package:starter/features/note/model/note_issue.dart';

// A rule has one job and no state, so it is a function, not a class.
typedef NoteRule<R extends NoteCreateRequest> = NoteIssue? Function(R request);

abstract final class NoteRules {
  static const maxAttachments = 10;
  static const maxItems = 50;

  // No rules: an empty list, so `issues` never needs a null check.
  static const task = <NoteRule<TaskNoteCreateRequest>>[];

  static const event = <NoteRule<EventNoteCreateRequest>>[_endsAfterStart];

  static const memory = <NoteRule<MemoryNoteCreateRequest>>[
    _memoryNotEmpty,
    _attachmentsWithinLimit,
  ];

  static const checklist = <NoteRule<ChecklistNoteCreateRequest>>[
    _checklistNotEmpty,
    _itemsWithinLimit,
  ];

  static const link = <NoteRule<LinkNoteCreateRequest>>[_urlValid];

  // Also gates the link preview, so the editor never asks for an invalid URL.
  static bool isWebUrl(String url) {
    final uri = Uri.tryParse(url.trim());

    return uri != null &&
        (uri.isScheme('http') || uri.isScheme('https')) &&
        uri.host.isNotEmpty;
  }
}

NoteIssue? _endsAfterStart(EventNoteCreateRequest request) =>
    request.endsAt.isAfter(request.startsAt)
    ? null
    : NoteIssue.endNotAfterStart;

NoteIssue? _memoryNotEmpty(MemoryNoteCreateRequest request) =>
    request.text.trim().isEmpty && request.attachmentIds.isEmpty
    ? NoteIssue.memoryEmpty
    : null;

NoteIssue? _attachmentsWithinLimit(MemoryNoteCreateRequest request) =>
    request.attachmentIds.length > NoteRules.maxAttachments
    ? NoteIssue.tooManyAttachments
    : null;

NoteIssue? _checklistNotEmpty(ChecklistNoteCreateRequest request) =>
    _filledItems(request).isEmpty ? NoteIssue.checklistEmpty : null;

NoteIssue? _itemsWithinLimit(ChecklistNoteCreateRequest request) =>
    _filledItems(request).length > NoteRules.maxItems
    ? NoteIssue.tooManyItems
    : null;

NoteIssue? _urlValid(LinkNoteCreateRequest request) =>
    NoteRules.isWebUrl(request.url) ? null : NoteIssue.urlInvalid;

Iterable<String> _filledItems(ChecklistNoteCreateRequest request) =>
    request.items.where((item) => item.trim().isNotEmpty);
