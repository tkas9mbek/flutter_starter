import 'package:starter/features/note/model/checklist_item.dart';
import 'package:starter/features/note/model/link_preview.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_attachment.dart';
import 'package:starter/features/note/model/note_attachment_kind.dart';
import 'package:starter/features/note/model/picked_attachment.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';

abstract final class MockNoteScenarios {
  static const pageSize = 10;

  // Page 1 serves the whole feed; page 2 fails, to show the load-more error.
  static const brokenSecondPageQuery = 'broken page';

  // A link whose preview cannot be fetched.
  static const unreachableUrl = 'https://unreachable.example.com';

  // A picked file the backend refuses after it is uploaded.
  static const rejectedByServerFileName = 'server_rejects_me.jpg';

  // Shares of a file reported while it uploads, one wait before each.
  static const uploadProgressSteps = [0.25, 0.5, 0.75, 1.0];

  // The mock picker serves these in turn per kind: each kind's first file
  // uploads, the second photo is refused by the server and the second video
  // is over the size limit.
  static const pickableFiles = _pickableFiles;

  // What the backend stores for an uploaded [file].
  static NoteAttachment uploaded(PickedAttachment file, {required String id}) =>
      NoteAttachment(
        id: id,
        name: file.name,
        kind: file.kind,
        sizeBytes: file.sizeBytes,
        url: 'https://cdn.example.com/${file.name}',
      );

  // Five notes of each kind, newest first. Includes an overdue task, a
  // half-done checklist and a memory with a video.
  static List<Note> seed() {
    final now = DateTime.now();

    return [
      ..._tasks(now),
      ..._events(now),
      ..._memories(now),
      ..._checklists(now),
      ..._links(now),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // The preview the backend would build for [url]; null when it has no host.
  static LinkPreview? previewFor(String url) {
    final host = Uri.tryParse(url)?.host.replaceFirst('www.', '') ?? '';

    return host.isEmpty ? null : LinkPreview(title: host, host: host);
  }

  static AppException noteNotFound() =>
      const ServerException(statusCode: 404, message: 'Note not found');

  static AppException itemNotFound() =>
      const ServerException(statusCode: 404, message: 'Item not found');

  // E.g. marking an event as done.
  static AppException actionNotAllowed() => const ServerException(
    statusCode: 409,
    message: 'Action is not allowed for this note',
  );

  static AppException linkUnreachable() => const ServerException(
    statusCode: 422,
    message: 'Link could not be reached',
  );

  static AppException attachmentTooLarge() => const ServerException(
    statusCode: 413,
    message: 'Attachment is too large',
  );

  static AppException attachmentNotFound() =>
      const ServerException(statusCode: 404, message: 'Attachment not found');

  static AppException pageUnavailable() => const ServerException(
    statusCode: 503,
    message: 'Page is temporarily unavailable',
  );
}

const _megabyte = 1024 * 1024;

const _pickableFiles = [
  PickedAttachment(
    path: '/mock/attachments/beach.jpg',
    name: 'beach.jpg',
    kind: NoteAttachmentKind.photo,
    sizeBytes: 2 * _megabyte,
  ),
  PickedAttachment(
    path: '/mock/attachments/${MockNoteScenarios.rejectedByServerFileName}',
    name: MockNoteScenarios.rejectedByServerFileName,
    kind: NoteAttachmentKind.photo,
    sizeBytes: 3 * _megabyte,
  ),
  PickedAttachment(
    path: '/mock/attachments/kitten.mp4',
    name: 'kitten.mp4',
    kind: NoteAttachmentKind.video,
    sizeBytes: 18 * _megabyte,
  ),
  PickedAttachment(
    path: '/mock/attachments/long_trip.mov',
    name: 'long_trip.mov',
    kind: NoteAttachmentKind.video,
    sizeBytes: 80 * _megabyte,
  ),
  PickedAttachment(
    path: '/mock/attachments/recipe.pdf',
    name: 'recipe.pdf',
    kind: NoteAttachmentKind.file,
    sizeBytes: _megabyte,
  ),
];

DateTime _hoursAgo(DateTime now, int hours) =>
    now.subtract(Duration(hours: hours));

DateTime _day(DateTime now, int days, {int hour = 0}) =>
    DateTime(now.year, now.month, now.day + days, hour);

List<Note> _tasks(DateTime now) => [
  Note.task(
    id: 'seed-task-1',
    title: 'Renew passport',
    text: 'Book the appointment online',
    createdAt: _hoursAgo(now, 1),
    dueDate: _day(now, -1),
  ),
  Note.task(
    id: 'seed-task-2',
    title: 'Pay the electricity bill',
    createdAt: _hoursAgo(now, 9),
    dueDate: _day(now, 0),
  ),
  Note.task(
    id: 'seed-task-3',
    title: 'Call the dentist',
    text: 'Ask about a Saturday slot',
    createdAt: _hoursAgo(now, 30),
  ),
  Note.task(
    id: 'seed-task-4',
    title: 'Return library books',
    createdAt: _hoursAgo(now, 55),
    dueDate: _day(now, -2),
    isDone: true,
  ),
  Note.task(
    id: 'seed-task-5',
    title: 'Plan the weekend trip',
    createdAt: _hoursAgo(now, 100),
    dueDate: _day(now, 5),
  ),
];

List<Note> _events(DateTime now) => [
  Note.event(
    id: 'seed-event-1',
    title: 'Team standup',
    createdAt: _hoursAgo(now, 3),
    startsAt: _day(now, 0, hour: 9),
    endsAt: _day(now, 0, hour: 10),
    location: 'Room 4',
  ),
  Note.event(
    id: 'seed-event-2',
    title: 'Dentist appointment',
    createdAt: _hoursAgo(now, 20),
    startsAt: _day(now, 1, hour: 14),
    endsAt: _day(now, 1, hour: 15),
    location: 'Smile Clinic',
  ),
  Note.event(
    id: 'seed-event-3',
    title: 'Book club',
    text: 'Finish the last two chapters',
    createdAt: _hoursAgo(now, 40),
    startsAt: _day(now, 3, hour: 19),
    endsAt: _day(now, 3, hour: 21),
  ),
  Note.event(
    id: 'seed-event-4',
    title: 'Product demo',
    createdAt: _hoursAgo(now, 70),
    startsAt: _day(now, 6, hour: 11),
    endsAt: _day(now, 6, hour: 12),
    location: 'Main office',
  ),
  Note.event(
    id: 'seed-event-5',
    title: "Anna's birthday dinner",
    createdAt: _hoursAgo(now, 120),
    startsAt: _day(now, 10, hour: 18),
    endsAt: _day(now, 10, hour: 22),
  ),
];

NoteAttachment _attachment(String id, NoteAttachmentKind kind, String name) =>
    NoteAttachment(
      id: id,
      name: name,
      kind: kind,
      sizeBytes: kind.maxBytes ~/ 4,
      url: 'https://cdn.example.com/$name',
    );

List<Note> _memories(DateTime now) => [
  Note.memory(
    id: 'seed-memory-1',
    title: 'First snow',
    text: 'The whole street turned white overnight',
    createdAt: _hoursAgo(now, 5),
    happenedOn: _day(now, 0),
    attachments: [
      _attachment('seed-a1', NoteAttachmentKind.video, 'street.mp4'),
    ],
  ),
  Note.memory(
    id: 'seed-memory-2',
    title: 'Graduation day',
    createdAt: _hoursAgo(now, 26),
    happenedOn: _day(now, -1),
    attachments: [
      _attachment('seed-a2', NoteAttachmentKind.photo, 'stage.jpg'),
      _attachment('seed-a3', NoteAttachmentKind.photo, 'family.jpg'),
    ],
  ),
  Note.memory(
    id: 'seed-memory-3',
    title: 'Trip to the lake',
    text: 'Cold water, warm tea, no signal',
    createdAt: _hoursAgo(now, 50),
    happenedOn: _day(now, -3),
  ),
  Note.memory(
    id: 'seed-memory-4',
    title: "Grandma's recipe",
    createdAt: _hoursAgo(now, 80),
    happenedOn: _day(now, -4),
    attachments: [
      _attachment('seed-a4', NoteAttachmentKind.file, 'pie_recipe.pdf'),
    ],
  ),
  Note.memory(
    id: 'seed-memory-5',
    title: 'Concert night',
    createdAt: _hoursAgo(now, 140),
    happenedOn: _day(now, -6),
    attachments: [
      _attachment('seed-a5', NoteAttachmentKind.photo, 'crowd.jpg'),
      _attachment('seed-a6', NoteAttachmentKind.video, 'encore.mp4'),
    ],
  ),
];

List<ChecklistItem> _items(String noteId, List<String> texts, int doneCount) =>
    texts.indexed
        .map(
          (entry) => ChecklistItem(
            id: '$noteId-${entry.$1}',
            text: entry.$2,
            isDone: entry.$1 < doneCount,
          ),
        )
        .toList();

List<Note> _checklists(DateTime now) => [
  Note.checklist(
    id: 'seed-checklist-1',
    title: 'Groceries',
    createdAt: _hoursAgo(now, 7),
    items: _items('seed-checklist-1', ['Milk', 'Bread', 'Eggs', 'Apples'], 2),
  ),
  Note.checklist(
    id: 'seed-checklist-2',
    title: 'Packing list',
    text: 'For the weekend trip',
    createdAt: _hoursAgo(now, 33),
    items: _items('seed-checklist-2', ['Tent', 'Torch', 'Boots'], 0),
  ),
  Note.checklist(
    id: 'seed-checklist-3',
    title: 'Moving day',
    createdAt: _hoursAgo(now, 60),
    items: _items('seed-checklist-3', ['Boxes', 'Van', 'Keys'], 3),
  ),
  Note.checklist(
    id: 'seed-checklist-4',
    title: 'Weekly review',
    createdAt: _hoursAgo(now, 90),
    items: _items('seed-checklist-4', ['Inbox zero', 'Plan next week'], 1),
  ),
  Note.checklist(
    id: 'seed-checklist-5',
    title: 'Gift ideas',
    createdAt: _hoursAgo(now, 130),
    items: _items('seed-checklist-5', ['Scarf', 'Board game'], 0),
  ),
];

Note _link({
  required String id,
  required String title,
  required String url,
  required int hoursAgo,
  required DateTime now,
}) => Note.link(
  id: id,
  title: title,
  url: url,
  createdAt: _hoursAgo(now, hoursAgo),
  preview: MockNoteScenarios.previewFor(url),
);

List<Note> _links(DateTime now) => [
  _link(
    id: 'seed-link-1',
    title: 'Freezed docs',
    url: 'https://pub.dev/packages/freezed',
    hoursAgo: 2,
    now: now,
  ),
  _link(
    id: 'seed-link-2',
    title: 'BLoC library',
    url: 'https://bloclibrary.dev',
    hoursAgo: 24,
    now: now,
  ),
  _link(
    id: 'seed-link-3',
    title: 'Flutter layout guide',
    url: 'https://docs.flutter.dev/ui/layout',
    hoursAgo: 45,
    now: now,
  ),
  _link(
    id: 'seed-link-4',
    title: 'Dart patterns',
    url: 'https://dart.dev/language/patterns',
    hoursAgo: 75,
    now: now,
  ),
  _link(
    id: 'seed-link-5',
    title: 'Design system ideas',
    url: 'https://www.example.com/design',
    hoursAgo: 110,
    now: now,
  ),
];
