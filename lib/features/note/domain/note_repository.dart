// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:starter/features/note/domain/attachment_picker_data_source.dart';
import 'package:starter/features/note/domain/note_data_source.dart';
import 'package:starter/features/note/model/link_preview.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_attachment.dart';
import 'package:starter/features/note/model/note_attachment_kind.dart';
import 'package:starter/features/note/model/note_create_request.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter/features/note/model/picked_attachment.dart';
import 'package:starter_toolkit/data/model/paginated_list_items.dart';
import 'package:starter_toolkit/data/repository_cache/repository_cache.dart';
import 'package:starter_toolkit/data/repository_executor/repository_executor.dart';

class NoteRepository {
  NoteRepository({
    required RepositoryExecutor readExecutor,
    required RepositoryExecutor writeExecutor,
    required RepositoryCache cache,
    required NoteDataSource dataSource,
    required AttachmentPickerDataSource attachmentPicker,
  }) : _readExecutor = readExecutor,
       _writeExecutor = writeExecutor,
       _cache = cache,
       _dataSource = dataSource,
       _attachmentPicker = attachmentPicker;

  // Reads are safe to repeat, so only they retry; a retried write could
  // create the same note twice.
  final RepositoryExecutor _readExecutor;
  final RepositoryExecutor _writeExecutor;
  final RepositoryCache _cache;
  final NoteDataSource _dataSource;
  final AttachmentPickerDataSource _attachmentPicker;

  final _changes = StreamController<void>.broadcast();

  // Fires after a note is created, changed or deleted, so every screen that
  // shows notes can reload. Needs a single shared repository instance.
  Stream<void> get changes => _changes.stream;

  Future<PaginatedListItems<Note>> getNotes({
    required int page,
    String query = '',
    NoteKind? kind,
  }) => _readExecutor.execute(
    () => _dataSource.getNotes(page: page, query: query, kind: kind),
  );

  Future<Note> createNote(NoteCreateRequest request) =>
      _write(() => _dataSource.createNote(request));

  Future<Note> setTaskDone(String id, {required bool isDone}) =>
      _write(() => _dataSource.setTaskDone(id, isDone: isDone));

  Future<Note> setChecklistItemDone(
    String id,
    String itemId, {
    required bool isDone,
  }) => _write(
    () => _dataSource.setChecklistItemDone(id, itemId, isDone: isDone),
  );

  Future<void> deleteNote(String id) =>
      _write(() => _dataSource.deleteNote(id));

  Future<LinkPreview> getLinkPreview(String url) => _cache.getOrFetch(
    () => _readExecutor.execute(() => _dataSource.getLinkPreview(url)),
    key: _linkPreviewKey(url),
  );

  Future<LinkPreview> refreshLinkPreview(String url) {
    _cache.invalidate(_linkPreviewKey(url));

    return getLinkPreview(url);
  }

  Set<NoteAttachmentKind> get attachmentKinds =>
      _attachmentPicker.supportedKinds;

  // Null when the user cancels.
  Future<PickedAttachment?> pickAttachment(NoteAttachmentKind kind) =>
      _writeExecutor.execute(() => _attachmentPicker.pick(kind));

  // A write, so never retried, but no note changed yet: `changes` stays quiet
  // until the note that holds the attachment is saved.
  Future<NoteAttachment> uploadAttachment(
    PickedAttachment file, {
    void Function(double progress)? onProgress,
  }) => _writeExecutor.execute(
    () => _dataSource.uploadAttachment(file, onProgress: onProgress),
  );

  Future<void> dispose() => _changes.close();

  Future<T> _write<T>(Future<T> Function() write) async {
    final result = await _writeExecutor.execute(write);
    if (!_changes.isClosed) {
      _changes.add(null);
    }

    return result;
  }

  String _linkPreviewKey(String url) => 'link_preview:$url';
}
