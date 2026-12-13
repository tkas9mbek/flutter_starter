import 'package:flutter_test/flutter_test.dart';
import 'package:starter/features/note/data/mock/mock_attachment_picker_data_source.dart';
import 'package:starter/features/note/data/mock/mock_note_data_source.dart';
import 'package:starter/features/note/domain/attachment_picker_data_source.dart';
import 'package:starter/features/note/domain/note_data_source.dart';
import 'package:starter/features/note/domain/note_repository.dart';
import 'package:starter_toolkit/data/mock/mock_network_behavior.dart';
import 'package:starter_toolkit/data/repository_cache/in_memory_repository_cache.dart';
import 'package:starter_toolkit/data/repository_executor/raw_repository_executor.dart';
import 'package:starter_toolkit/data/repository_executor/repository_executor_extensions.dart';

// A real NoteRepository with no retry, over the instant twins unless a source is given. Call it inside a test.
NoteRepository buildNoteRepository({
  NoteDataSource? dataSource,
  AttachmentPickerDataSource? attachmentPicker,
}) {
  final base = const RawRepositoryExecutor().withErrorHandling();
  final repository = NoteRepository(
    readExecutor: base,
    writeExecutor: base,
    cache: InMemoryRepositoryCache(),
    dataSource:
        dataSource ?? MockNoteDataSource(const MockNetworkBehavior.instant()),
    attachmentPicker: attachmentPicker ?? MockAttachmentPickerDataSource(),
  );
  addTearDown(repository.dispose);

  return repository;
}
