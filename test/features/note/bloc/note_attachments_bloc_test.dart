import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:starter/features/note/domain/attachment_picker_data_source.dart';
import 'package:starter/features/note/domain/note_data_source.dart';
import 'package:starter/features/note/domain/note_repository.dart';
import 'package:starter/features/note/model/note_attachment.dart';
import 'package:starter/features/note/model/note_attachment_kind.dart';
import 'package:starter/features/note/model/note_issue.dart';
import 'package:starter/features/note/model/note_rules.dart';
import 'package:starter/features/note/model/picked_attachment.dart';
import 'package:starter/features/note/ui/editor/bloc/note_attachments_bloc.dart';
import 'package:starter_test_support/dispatch_twice_while_held.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';

import '../data/build_note_repository.dart';
import '../model/note_mock_models.dart';

class _MockNoteRepository extends Mock implements NoteRepository {}

class _MockNoteDataSource extends Mock implements NoteDataSource {}

class _MockAttachmentPicker extends Mock
    implements AttachmentPickerDataSource {}

void main() {
  late _MockNoteRepository repository;

  const kinds = {NoteAttachmentKind.photo, NoteAttachmentKind.video};
  const photo = PickedAttachment(
    path: '/gallery/beach.jpg',
    name: 'beach.jpg',
    kind: NoteAttachmentKind.photo,
    sizeBytes: 2 * 1024 * 1024,
  );
  final oversizePhoto = photo.copyWith(
    sizeBytes: NoteAttachmentKind.photo.maxBytes + 1,
  );
  final attachment = NoteMockModels.attachment;

  NoteAttachmentsState withUpload(NoteAttachmentUploadStatus status) =>
      NoteAttachmentsState(
        kinds: kinds,
        pickCount: 1,
        uploads: [
          NoteAttachmentUpload(id: 'upload-1', file: photo, status: status),
        ],
      );

  setUpAll(() {
    registerFallbackValue(photo);
    registerFallbackValue(NoteAttachmentKind.photo);
  });

  setUp(() {
    repository = _MockNoteRepository();
    when(() => repository.attachmentKinds).thenReturn(kinds);
  });

  test(
    'initial state offers the picker kinds and holds no uploads',
    () => expect(
      NoteAttachmentsBloc(repository).state,
      const NoteAttachmentsState(kinds: kinds),
    ),
  );

  group('on pickRequested() event', () {
    blocTest<NoteAttachmentsBloc, NoteAttachmentsState>(
      'uploads with non-decreasing progress and ends done',
      build: () {
        when(
          () => repository.pickAttachment(NoteAttachmentKind.photo),
        ).thenAnswer((_) async => photo);
        when(
          () => repository.uploadAttachment(
            photo,
            onProgress: any(named: 'onProgress'),
          ),
        ).thenAnswer((invocation) async {
          final onProgress =
              invocation.namedArguments[#onProgress]
                  as void Function(double progress)?;
          onProgress?.call(0.5);
          onProgress?.call(0.4);
          onProgress?.call(1);

          return attachment;
        });

        return NoteAttachmentsBloc(repository);
      },
      act: (bloc) => bloc.add(
        const NoteAttachmentsEvent.pickRequested(NoteAttachmentKind.photo),
      ),
      expect: () => [
        withUpload(const NoteAttachmentUploadStatus.uploading()),
        withUpload(const NoteAttachmentUploadStatus.uploading(progress: 0.5)),
        withUpload(const NoteAttachmentUploadStatus.uploading(progress: 1)),
        withUpload(NoteAttachmentUploadStatus.success(attachment)),
      ],
      verify: (bloc) {
        expect(bloc.state.attachmentIds, [attachment.id]);
        expect(bloc.state.isBusy, isFalse);
      },
    );

    blocTest<NoteAttachmentsBloc, NoteAttachmentsState>(
      'a cancelled pick changes nothing and uploads nothing',
      build: () {
        when(
          () => repository.pickAttachment(any()),
        ).thenAnswer((_) async => null);

        return NoteAttachmentsBloc(repository);
      },
      act: (bloc) => bloc.add(
        const NoteAttachmentsEvent.pickRequested(NoteAttachmentKind.photo),
      ),
      expect: () => <NoteAttachmentsState>[],
      verify: (_) => verifyNever(
        () => repository.uploadAttachment(
          any(),
          onProgress: any(named: 'onProgress'),
        ),
      ),
    );

    blocTest<NoteAttachmentsBloc, NoteAttachmentsState>(
      'a file over its kind limit is rejected and never uploaded',
      build: () {
        when(
          () => repository.pickAttachment(any()),
        ).thenAnswer((_) async => oversizePhoto);

        return NoteAttachmentsBloc(repository);
      },
      act: (bloc) => bloc.add(
        const NoteAttachmentsEvent.pickRequested(NoteAttachmentKind.photo),
      ),
      expect: () => [
        NoteAttachmentsState(
          kinds: kinds,
          pickCount: 1,
          uploads: [
            NoteAttachmentUpload(
              id: 'upload-1',
              file: oversizePhoto,
              status: const NoteAttachmentUploadStatus.rejected(
                NoteIssue.attachmentTooLarge,
              ),
            ),
          ],
        ),
      ],
      verify: (bloc) {
        expect(bloc.state.attachmentIds, isEmpty);
        verifyNever(
          () => repository.uploadAttachment(
            any(),
            onProgress: any(named: 'onProgress'),
          ),
        );
      },
    );

    blocTest<NoteAttachmentsBloc, NoteAttachmentsState>(
      'a failing picker keeps the uploads and reports its exception',
      build: () {
        when(() => repository.pickAttachment(any())).thenThrow(
          const UnknownException(
            error: 'Photo access denied',
            stackTrace: StackTrace.empty,
          ),
        );

        return NoteAttachmentsBloc(repository);
      },
      act: (bloc) => bloc.add(
        const NoteAttachmentsEvent.pickRequested(NoteAttachmentKind.photo),
      ),
      expect: () => [
        isA<NoteAttachmentsState>()
            .having((state) => state.uploads, 'uploads', isEmpty)
            .having((state) => state.pickException, 'exception', isNotNull),
      ],
    );

    blocTest<NoteAttachmentsBloc, NoteAttachmentsState>(
      'at the attachment limit the picker is not opened',
      build: () => NoteAttachmentsBloc(repository),
      seed: () => NoteAttachmentsState(
        kinds: kinds,
        uploads: List.generate(
          NoteRules.maxAttachments,
          (i) => NoteAttachmentUpload(
            id: 'upload-$i',
            file: photo,
            status: NoteAttachmentUploadStatus.success(attachment),
          ),
        ),
      ),
      act: (bloc) => bloc.add(
        const NoteAttachmentsEvent.pickRequested(NoteAttachmentKind.photo),
      ),
      expect: () => <NoteAttachmentsState>[],
      verify: (_) => verifyNever(() => repository.pickAttachment(any())),
    );

    blocTest<NoteAttachmentsBloc, NoteAttachmentsState>(
      'while an upload runs the picker is not opened',
      build: () => NoteAttachmentsBloc(repository),
      seed: () => withUpload(const NoteAttachmentUploadStatus.uploading()),
      act: (bloc) => bloc.add(
        const NoteAttachmentsEvent.pickRequested(NoteAttachmentKind.photo),
      ),
      expect: () => <NoteAttachmentsState>[],
      verify: (_) => verifyNever(() => repository.pickAttachment(any())),
    );
  });

  group('on retried() event', () {
    blocTest<NoteAttachmentsBloc, NoteAttachmentsState>(
      'a failed upload ends failed, and a retry uploads it again',
      build: () {
        var calls = 0;
        when(
          () => repository.pickAttachment(any()),
        ).thenAnswer((_) async => photo);
        when(
          () => repository.uploadAttachment(
            photo,
            onProgress: any(named: 'onProgress'),
          ),
        ).thenAnswer(
          (_) async =>
              calls++ == 0 ? throw const NoInternetException() : attachment,
        );

        return NoteAttachmentsBloc(repository);
      },
      act: (bloc) async {
        bloc.add(
          const NoteAttachmentsEvent.pickRequested(NoteAttachmentKind.photo),
        );
        await pumpEventQueue();
        bloc.add(const NoteAttachmentsEvent.retried('upload-1'));
      },
      expect: () => [
        withUpload(const NoteAttachmentUploadStatus.uploading()),
        withUpload(
          const NoteAttachmentUploadStatus.failure(NoInternetException()),
        ),
        withUpload(const NoteAttachmentUploadStatus.uploading()),
        withUpload(NoteAttachmentUploadStatus.success(attachment)),
      ],
    );

    blocTest<NoteAttachmentsBloc, NoteAttachmentsState>(
      'only a failed upload is retried',
      build: () => NoteAttachmentsBloc(repository),
      seed: () => withUpload(NoteAttachmentUploadStatus.success(attachment)),
      act: (bloc) => bloc.add(const NoteAttachmentsEvent.retried('upload-1')),
      expect: () => <NoteAttachmentsState>[],
    );

    final video = photo.copyWith(
      path: '/gallery/waves.mp4',
      name: 'waves.mp4',
      kind: NoteAttachmentKind.video,
    );
    late Completer<NoteAttachment> heldPhoto;

    blocTest<NoteAttachmentsBloc, NoteAttachmentsState>(
      'a retry of a second failed upload runs while the first one retries',
      build: () {
        heldPhoto = Completer<NoteAttachment>();
        when(
          () => repository.uploadAttachment(
            photo,
            onProgress: any(named: 'onProgress'),
          ),
        ).thenAnswer((_) => heldPhoto.future);
        when(
          () => repository.uploadAttachment(
            video,
            onProgress: any(named: 'onProgress'),
          ),
        ).thenAnswer((_) async => attachment);

        return NoteAttachmentsBloc(repository);
      },
      seed: () => NoteAttachmentsState(
        kinds: kinds,
        pickCount: 2,
        uploads: [
          const NoteAttachmentUpload(
            id: 'upload-1',
            file: photo,
            status: NoteAttachmentUploadStatus.failure(NoInternetException()),
          ),
          NoteAttachmentUpload(
            id: 'upload-2',
            file: video,
            status: const NoteAttachmentUploadStatus.failure(
              NoInternetException(),
            ),
          ),
        ],
      ),
      act: (bloc) async {
        bloc.add(const NoteAttachmentsEvent.retried('upload-1'));
        await pumpEventQueue();
        bloc.add(const NoteAttachmentsEvent.retried('upload-2'));
        await pumpEventQueue();
      },
      verify: (bloc) {
        verify(
          () => repository.uploadAttachment(
            video,
            onProgress: any(named: 'onProgress'),
          ),
        ).called(1);
        expect(bloc.state.attachmentIds, [attachment.id]);
      },
    );

    blocTest<NoteAttachmentsBloc, NoteAttachmentsState>(
      'a second retry of the same row while it uploads sends no second file',
      build: () {
        heldPhoto = Completer<NoteAttachment>();
        when(
          () => repository.uploadAttachment(
            photo,
            onProgress: any(named: 'onProgress'),
          ),
        ).thenAnswer((_) => heldPhoto.future);

        return NoteAttachmentsBloc(repository);
      },
      seed: () => withUpload(
        const NoteAttachmentUploadStatus.failure(NoInternetException()),
      ),
      act: (bloc) => dispatchTwiceWhileHeld(
        bloc,
        const NoteAttachmentsEvent.retried('upload-1'),
        () => heldPhoto.complete(attachment),
      ),
      expect: () => [
        withUpload(const NoteAttachmentUploadStatus.uploading()),
        withUpload(NoteAttachmentUploadStatus.success(attachment)),
      ],
      verify: (_) => verify(
        () => repository.uploadAttachment(
          photo,
          onProgress: any(named: 'onProgress'),
        ),
      ).called(1),
    );
  });

  blocTest<NoteAttachmentsBloc, NoteAttachmentsState>(
    'removed() drops the entry and its id',
    build: () => NoteAttachmentsBloc(repository),
    seed: () => withUpload(NoteAttachmentUploadStatus.success(attachment)),
    act: (bloc) => bloc.add(const NoteAttachmentsEvent.removed('upload-1')),
    expect: () => [const NoteAttachmentsState(kinds: kinds, pickCount: 1)],
    verify: (bloc) => expect(bloc.state.attachmentIds, isEmpty),
  );

  group('double dispatch', () {
    late _MockNoteDataSource dataSource;
    late _MockAttachmentPicker picker;
    late Completer<NoteAttachment> heldUpload;

    blocTest<NoteAttachmentsBloc, NoteAttachmentsState>(
      'a second pick while the first uploads opens no picker, sends no file',
      build: () {
        dataSource = _MockNoteDataSource();
        picker = _MockAttachmentPicker();
        heldUpload = Completer<NoteAttachment>();
        when(() => picker.supportedKinds).thenReturn(kinds);
        when(() => picker.pick(any())).thenAnswer((_) async => photo);
        when(
          () => dataSource.uploadAttachment(
            any(),
            onProgress: any(named: 'onProgress'),
          ),
        ).thenAnswer((_) => heldUpload.future);

        return NoteAttachmentsBloc(
          buildNoteRepository(dataSource: dataSource, attachmentPicker: picker),
        );
      },
      act: (bloc) => dispatchTwiceWhileHeld(
        bloc,
        const NoteAttachmentsEvent.pickRequested(NoteAttachmentKind.photo),
        () => heldUpload.complete(attachment),
      ),
      expect: () => [
        withUpload(const NoteAttachmentUploadStatus.uploading()),
        withUpload(NoteAttachmentUploadStatus.success(attachment)),
      ],
      verify: (_) {
        verify(() => picker.pick(NoteAttachmentKind.photo)).called(1);
        verify(
          () => dataSource.uploadAttachment(
            photo,
            onProgress: any(named: 'onProgress'),
          ),
        ).called(1);
      },
    );
  });
}
