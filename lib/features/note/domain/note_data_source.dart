import 'package:starter/features/note/model/link_preview.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_attachment.dart';
import 'package:starter/features/note/model/note_create_request.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter/features/note/model/picked_attachment.dart';
import 'package:starter_toolkit/data/model/paginated_list_items.dart';

abstract class NoteDataSource {
  // An empty query and a null kind mean "no filter".
  Future<PaginatedListItems<Note>> getNotes({
    required int page,
    String query = '',
    NoteKind? kind,
  });

  Future<Note> createNote(NoteCreateRequest request);

  Future<Note> setTaskDone(String id, {required bool isDone});

  Future<Note> setChecklistItemDone(
    String id,
    String itemId, {
    required bool isDone,
  });

  Future<void> deleteNote(String id);

  Future<LinkPreview> getLinkPreview(String url);

  // [onProgress] gets the sent share of the file, from 0 to 1.
  Future<NoteAttachment> uploadAttachment(
    PickedAttachment file, {
    void Function(double progress)? onProgress,
  });
}
