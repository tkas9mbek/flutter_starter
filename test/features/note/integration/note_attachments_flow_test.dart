import 'package:flutter_test/flutter_test.dart';
import 'package:starter/features/note/data/mock/mock_attachment_picker_data_source.dart';
import 'package:starter/features/note/data/mock/mock_note_data_source.dart';
import 'package:starter/features/note/data/mock/mock_note_scenarios.dart';
import 'package:starter/features/note/domain/note_repository.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_attachment_kind.dart';
import 'package:starter/features/note/model/note_create_request.dart';
import 'package:starter/features/note/model/note_issue.dart';
import 'package:starter/features/note/ui/editor/bloc/note_attachments_bloc.dart';
import 'package:starter/features/note/ui/editor/bloc/note_editor_bloc.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/data/mock/mock_network_behavior.dart';
import 'package:starter_toolkit/data/repository_cache/in_memory_repository_cache.dart';
import 'package:starter_toolkit/data/repository_executor/raw_repository_executor.dart';
import 'package:starter_toolkit/data/repository_executor/repository_executor_extensions.dart';

void main() {
  late NoteRepository repository;
  late NoteAttachmentsBloc attachments;

  setUp(() {
    final base = const RawRepositoryExecutor().withErrorHandling();
    repository = NoteRepository(
      readExecutor: base,
      writeExecutor: base,
      cache: InMemoryRepositoryCache(),
      dataSource: MockNoteDataSource(const MockNetworkBehavior.instant()),
      attachmentPicker: MockAttachmentPickerDataSource(),
    );
    attachments = NoteAttachmentsBloc(repository);
    addTearDown(() async {
      await attachments.close();
      await repository.dispose();
    });
  });

  // Settled once [count] files are listed and none is still uploading.
  Future<NoteAttachmentsState> picked(NoteAttachmentKind kind, int count) {
    attachments.add(NoteAttachmentsEvent.pickRequested(kind));

    return attachments.stream.firstWhere(
      (state) => state.uploads.length == count && !state.isBusy,
    );
  }

  test(
    'the mock picker offers photo, video and file',
    () => expect(attachments.state.kinds, {
      NoteAttachmentKind.photo,
      NoteAttachmentKind.video,
      NoteAttachmentKind.file,
    }),
  );

  test('a picked photo uploads and the saved memory holds it', () async {
    final state = await picked(NoteAttachmentKind.photo, 1);
    final upload = state.uploads.single;
    final editor = NoteEditorBloc(repository);
    addTearDown(editor.close);

    editor.add(
      NoteEditorEvent.submitted(
        NoteCreateRequest.memory(
          title: 'Beach day',
          happenedOn: DateTime(2030, 6, 1),
          attachmentIds: state.attachmentIds,
        ),
      ),
    );
    final saved = await editor.stream.firstWhere(
      (state) => state is! LoadingNoteEditorState,
    );

    expect(upload.status, isA<DoneNoteAttachmentStatus>());
    expect(
      saved,
      isA<SuccessNoteEditorState>().having(
        (success) => success.note,
        'note',
        isA<MemoryNote>().having(
          (memory) => memory.attachments.single,
          'attachment',
          (upload.status as DoneNoteAttachmentStatus).attachment,
        ),
      ),
    );
    expect(
      (upload.status as DoneNoteAttachmentStatus).attachment.name,
      upload.file.name,
    );
  });

  test('the server-rejected file ends failed with the backend 413', () async {
    await picked(NoteAttachmentKind.photo, 1);
    final state = await picked(NoteAttachmentKind.photo, 2);

    final rejected = state.uploads.last;
    expect(rejected.file.name, MockNoteScenarios.rejectedByServerFileName);
    expect(
      rejected.status,
      isA<FailedNoteAttachmentStatus>().having(
        (failed) => failed.exception,
        'exception',
        isA<ServerException>().having(
          (exception) => exception.statusCode,
          'statusCode',
          413,
        ),
      ),
    );
    expect(state.attachmentIds, hasLength(1));
  });

  test('the oversize video is rejected before it is sent', () async {
    await picked(NoteAttachmentKind.video, 1);
    final state = await picked(NoteAttachmentKind.video, 2);

    expect(
      state.uploads.last.status,
      const NoteAttachmentUploadStatus.rejected(NoteIssue.attachmentTooLarge),
    );
  });
}
