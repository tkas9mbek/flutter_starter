import 'package:dio/dio.dart';
import 'package:starter/features/note/domain/note_data_source.dart';
import 'package:starter/features/note/model/link_preview.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_attachment.dart';
import 'package:starter/features/note/model/note_attachment_strategy.dart';
import 'package:starter/features/note/model/note_create_request.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter/features/note/model/picked_attachment.dart';
import 'package:starter_toolkit/data/client/api_client.dart';
import 'package:starter_toolkit/data/client/http_method.dart';
import 'package:starter_toolkit/data/model/paginated_list_items.dart';

class ApiNoteDataSource implements NoteDataSource {
  const ApiNoteDataSource(this._client);

  final ApiClient _client;

  @override
  Future<PaginatedListItems<Note>> getNotes({
    required int page,
    String query = '',
    NoteKind? kind,
  }) => _client.requestJson<PaginatedListItems<Note>>(
    method: HttpMethod.get,
    path: '/notes',
    queryParameters: {
      'page': page,
      if (query.isNotEmpty) ...{'query': query},
      if (kind != null) ...{'kind': kind.name},
    },
    fromJson: (json) => PaginatedListItems.fromJson(
      json,
      (element) => Note.fromJson(element! as Map<String, dynamic>),
    ),
  );

  @override
  Future<Note> createNote(NoteCreateRequest request) =>
      _client.requestJson<Note>(
        method: HttpMethod.post,
        path: '/notes',
        body: request.toJson(),
        fromJson: Note.fromJson,
      );

  @override
  Future<Note> setTaskDone(String id, {required bool isDone}) =>
      _client.requestJson<Note>(
        method: HttpMethod.patch,
        path: '/notes/$id',
        body: {'isDone': isDone},
        fromJson: Note.fromJson,
      );

  @override
  Future<Note> setChecklistItemDone(
    String id,
    String itemId, {
    required bool isDone,
  }) => _client.requestJson<Note>(
    method: HttpMethod.patch,
    path: '/notes/$id/items/$itemId',
    body: {'isDone': isDone},
    fromJson: Note.fromJson,
  );

  @override
  Future<void> deleteNote(String id) =>
      _client.requestVoid(method: HttpMethod.delete, path: '/notes/$id');

  @override
  Future<LinkPreview> getLinkPreview(String url) =>
      _client.requestJson<LinkPreview>(
        method: HttpMethod.get,
        path: '/notes/link-preview',
        queryParameters: {'url': url},
        fromJson: LinkPreview.fromJson,
      );

  @override
  Future<NoteAttachment> uploadAttachment(
    PickedAttachment file, {
    void Function(double progress)? onProgress,
  }) async {
    final strategy = NoteAttachmentStrategy.from(file.kind);
    final body = FormData.fromMap({
      ...strategy.buildUploadFields(file),
      'file': await MultipartFile.fromFile(
        file.path,
        filename: file.name,
        contentType: DioMediaType.parse(strategy.detectContentType(file.name)),
      ),
    });

    return _client.requestJson<NoteAttachment>(
      method: HttpMethod.post,
      path: '/notes/attachments',
      body: body,
      fromJson: NoteAttachment.fromJson,
      onSendProgress: switch (onProgress) {
        final report? => (sent, total) => report(total > 0 ? sent / total : 0),
        null => null,
      },
    );
  }
}
