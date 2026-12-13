import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter/features/note/data/api_note_data_source.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_attachment_kind.dart';
import 'package:starter/features/note/model/note_create_request.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter/features/note/model/picked_attachment.dart';
import 'package:starter_test_support/mock_json_api.dart';
import 'package:starter_test_support/recorded_request.dart';
import 'package:starter_toolkit/data/client/http_method.dart';

import '../model/note_mock_models.dart';

Matcher _request(
  HttpMethod method,
  String path, {
  Map<String, dynamic> query = const {},
  Object? body,
}) => isA<RecordedRequest>()
    .having((request) => request.method, 'method', method)
    .having((request) => request.path, 'path', path)
    .having((request) => request.query, 'query', query)
    .having((request) => request.body, 'body', body);

void main() {
  late MockJsonApi api;
  late ApiNoteDataSource dataSource;

  setUp(() {
    api = MockJsonApi();
    dataSource = ApiNoteDataSource(api.apiClient);
  });

  group('getNotes', () {
    test('sends page, query and kind and decodes every variant', () async {
      api.reply('/notes', NoteMockModels.rawNotesPage);

      final result = await dataSource.getNotes(
        page: 2,
        query: 'a',
        kind: NoteKind.link,
      );

      expect(api.requests, [
        _request(
          HttpMethod.get,
          '/notes',
          query: {'page': 2, 'query': 'a', 'kind': 'link'},
        ),
      ]);
      expect(result.elements, NoteMockModels.all);
      expect(result.elements.last, isA<UnknownNote>());
      expect(result.countPages, 2);
    });

    test('leaves out an empty query and a missing kind', () async {
      api.reply('/notes', NoteMockModels.rawNotesPage);

      await dataSource.getNotes(page: 1);

      expect(api.requests, [
        _request(HttpMethod.get, '/notes', query: {'page': 1}),
      ]);
    });
  });

  group('createNote', () {
    final table =
        <
          String,
          (NoteCreateRequest, Map<String, dynamic>, Map<String, dynamic>)
        >{
          'task': (
            NoteCreateRequest.task(
              title: 'Renew passport',
              dueDate: DateTime(2025, 1, 20),
            ),
            {
              'kind': 'task',
              'title': 'Renew passport',
              'text': '',
              'dueDate': '2025-01-20T00:00:00.000',
            },
            NoteMockModels.rawTask,
          ),
          'event': (
            NoteCreateRequest.event(
              title: 'Team offsite',
              startsAt: DateTime(2025, 1, 24, 10),
              endsAt: DateTime(2025, 1, 24, 17),
              location: 'Main office',
            ),
            {
              'kind': 'event',
              'title': 'Team offsite',
              'text': '',
              'startsAt': '2025-01-24T10:00:00.000',
              'endsAt': '2025-01-24T17:00:00.000',
              'location': 'Main office',
            },
            NoteMockModels.rawEvent,
          ),
          'memory': (
            NoteCreateRequest.memory(
              title: 'First snow',
              text: 'White street',
              happenedOn: DateTime(2025, 1, 12),
              attachmentIds: ['a1'],
            ),
            {
              'kind': 'memory',
              'title': 'First snow',
              'text': 'White street',
              'happenedOn': '2025-01-12T00:00:00.000',
              'attachmentIds': ['a1'],
            },
            NoteMockModels.rawMemory,
          ),
          'checklist': (
            const NoteCreateRequest.checklist(
              title: 'Groceries',
              items: ['Milk', 'Bread'],
            ),
            {
              'kind': 'checklist',
              'title': 'Groceries',
              'text': '',
              'items': ['Milk', 'Bread'],
            },
            NoteMockModels.rawChecklist,
          ),
          'link': (
            const NoteCreateRequest.link(
              title: 'Freezed docs',
              url: 'https://www.example.com/a?b',
            ),
            {
              'kind': 'link',
              'title': 'Freezed docs',
              'text': '',
              'url': 'https://www.example.com/a?b',
            },
            NoteMockModels.rawLink,
          ),
        };

    table.forEach(
      (name, row) =>
          test('POSTs the $name body and decodes the reply', () async {
            final (request, body, rawReply) = row;
            api.reply('/notes', rawReply, method: HttpMethod.post);

            final result = await dataSource.createNote(request);

            expect(result, Note.fromJson(rawReply));
            expect(result.kind?.name, name);
            expect(api.requests, [
              _request(HttpMethod.post, '/notes', body: body),
            ]);
          }),
    );
  });

  group('changes', () {
    test('deleteNote sends one DELETE', () async {
      api.reply('/notes/1', null, method: HttpMethod.delete);

      await dataSource.deleteNote('1');

      expect(api.requests, [_request(HttpMethod.delete, '/notes/1')]);
    });

    test('setTaskDone PATCHes isDone and decodes the task', () async {
      final done = NoteMockModels.rawTask..['isDone'] = true;
      api.reply('/notes/1', done, method: HttpMethod.patch);

      final result = await dataSource.setTaskDone('1', isDone: true);

      expect((result as TaskNote).isDone, isTrue);
      expect(api.requests, [
        _request(HttpMethod.patch, '/notes/1', body: {'isDone': true}),
      ]);
    });

    test('setChecklistItemDone PATCHes the item', () async {
      api.reply(
        '/notes/4/items/i3',
        NoteMockModels.rawChecklist,
        method: HttpMethod.patch,
      );

      final result = await dataSource.setChecklistItemDone(
        '4',
        'i3',
        isDone: true,
      );

      expect(result, NoteMockModels.checklist);
      expect(api.requests, [
        _request(HttpMethod.patch, '/notes/4/items/i3', body: {'isDone': true}),
      ]);
    });
  });

  test('getLinkPreview sends the url and decodes the preview', () async {
    api.reply('/notes/link-preview', NoteMockModels.rawLinkPreview);

    final result = await dataSource.getLinkPreview('https://example.com');

    expect(result, NoteMockModels.linkPreview);
    expect(api.requests, [
      _request(
        HttpMethod.get,
        '/notes/link-preview',
        query: {'url': 'https://example.com'},
      ),
    ]);
  });

  test(
    'uploadAttachment posts the file as multipart and decodes the attachment',
    () async {
      final directory = Directory.systemTemp.createTempSync('note_upload');
      addTearDown(() => directory.deleteSync(recursive: true));
      final file = File('${directory.path}/beach.jpg')
        ..writeAsBytesSync(List.filled(16, 0));
      api.reply(
        '/notes/attachments',
        NoteMockModels.rawAttachment,
        method: HttpMethod.post,
      );

      final result = await dataSource.uploadAttachment(
        PickedAttachment(
          path: file.path,
          name: 'beach.jpg',
          kind: NoteAttachmentKind.photo,
          sizeBytes: 16,
        ),
      );

      expect(result, NoteMockModels.attachment);
      final request = api.requests.single;
      expect(request.method, HttpMethod.post);
      expect(request.path, '/notes/attachments');
      final body = request.body! as FormData;
      expect(Map.fromEntries(body.fields), {'kind': 'photo'});
      final upload = body.files.single;
      expect(upload.key, 'file');
      expect(upload.value.filename, 'beach.jpg');
      expect(upload.value.contentType.toString(), 'image/jpeg');
      expect(upload.value.length, 16);
    },
  );
}
