import 'package:starter/features/note/domain/note_data_source.dart';
import 'package:starter/features/note/model/link_preview.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_attachment.dart';
import 'package:starter/features/note/model/note_create_request.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter/features/note/model/picked_attachment.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/data/model/paginated_list_items.dart';

class ThrowingNoteDataSource implements NoteDataSource {
  const ThrowingNoteDataSource();

  @override
  Future<PaginatedListItems<Note>> getNotes({
    required int page,
    String query = '',
    NoteKind? kind,
  }) async => throw const NoInternetException();

  @override
  Future<Note> createNote(NoteCreateRequest request) async =>
      throw const NoInternetException();

  @override
  Future<Note> setTaskDone(String id, {required bool isDone}) async =>
      throw const NoInternetException();

  @override
  Future<Note> setChecklistItemDone(
    String id,
    String itemId, {
    required bool isDone,
  }) async => throw const NoInternetException();

  @override
  Future<void> deleteNote(String id) async => throw const NoInternetException();

  @override
  Future<LinkPreview> getLinkPreview(String url) async =>
      throw const NoInternetException();

  @override
  Future<NoteAttachment> uploadAttachment(
    PickedAttachment file, {
    void Function(double progress)? onProgress,
  }) async => throw const NoInternetException();
}
