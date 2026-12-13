import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:starter/features/note/data/mock/mock_attachment_picker_data_source.dart';
import 'package:starter/features/note/domain/note_data_source.dart';
import 'package:starter/features/note/domain/note_repository.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_create_request.dart';
import 'package:starter/features/note/model/note_issue.dart';
import 'package:starter/features/note/ui/editor/bloc/note_editor_bloc.dart';
import 'package:starter_test_support/dispatch_twice_while_held.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/data/repository_cache/in_memory_repository_cache.dart';
import 'package:starter_toolkit/data/repository_executor/raw_repository_executor.dart';
import 'package:starter_toolkit/data/repository_executor/repository_executor_extensions.dart';

import '../model/note_mock_models.dart';

class _MockNoteRepository extends Mock implements NoteRepository {}

class _MockNoteDataSource extends Mock implements NoteDataSource {}

void main() {
  late _MockNoteRepository repository;

  const request = NoteCreateRequest.task(title: 'Renew passport');
  final invalidEvent = NoteCreateRequest.event(
    title: 'Standup',
    startsAt: DateTime(2025, 1, 20, 10),
    endsAt: DateTime(2025, 1, 20, 9),
  );

  setUpAll(() => registerFallbackValue(request));

  setUp(() => repository = _MockNoteRepository());

  test(
    'initial state is initial()',
    () => expect(
      NoteEditorBloc(repository).state,
      const NoteEditorState.initial(),
    ),
  );

  group('on submitted() event', () {
    blocTest<NoteEditorBloc, NoteEditorState>(
      'emits [loading, success] with the created note',
      build: () {
        when(
          () => repository.createNote(request),
        ).thenAnswer((_) async => NoteMockModels.task);

        return NoteEditorBloc(repository);
      },
      act: (bloc) => bloc.add(const NoteEditorEvent.submitted(request)),
      expect: () => [
        const NoteEditorState.loading(),
        NoteEditorState.success(NoteMockModels.task),
      ],
    );

    blocTest<NoteEditorBloc, NoteEditorState>(
      'emits [loading, failure] when the repository throws',
      build: () {
        when(
          () => repository.createNote(any()),
        ).thenThrow(const NoInternetException());

        return NoteEditorBloc(repository);
      },
      act: (bloc) => bloc.add(const NoteEditorEvent.submitted(request)),
      expect: () => [
        const NoteEditorState.loading(),
        isA<FailureNoteEditorState>().having(
          (state) => state.exception,
          'exception',
          isNotNull,
        ),
      ],
    );

    blocTest<NoteEditorBloc, NoteEditorState>(
      'an event that ends before it starts is invalid and never sent',
      build: () => NoteEditorBloc(repository),
      act: (bloc) => bloc.add(NoteEditorEvent.submitted(invalidEvent)),
      expect: () => [
        const NoteEditorState.loading(),
        const NoteEditorState.invalid([NoteIssue.endNotAfterStart]),
      ],
      verify: (_) => verifyNever(() => repository.createNote(any())),
    );

    blocTest<NoteEditorBloc, NoteEditorState>(
      'the same invalid request twice reaches listeners twice',
      build: () => NoteEditorBloc(repository),
      act: (bloc) async {
        bloc.add(NoteEditorEvent.submitted(invalidEvent));
        await pumpEventQueue();
        bloc.add(NoteEditorEvent.submitted(invalidEvent));
      },
      expect: () => [
        const NoteEditorState.loading(),
        const NoteEditorState.invalid([NoteIssue.endNotAfterStart]),
        const NoteEditorState.loading(),
        const NoteEditorState.invalid([NoteIssue.endNotAfterStart]),
      ],
    );

    late _MockNoteDataSource dataSource;
    late Completer<Note> heldCreate;

    blocTest<NoteEditorBloc, NoteEditorState>(
      'drops a second submit while the first is pending',
      build: () {
        dataSource = _MockNoteDataSource();
        heldCreate = Completer<Note>();
        when(
          () => dataSource.createNote(any()),
        ).thenAnswer((_) => heldCreate.future);
        final base = const RawRepositoryExecutor().withErrorHandling();
        final noteRepository = NoteRepository(
          readExecutor: base,
          writeExecutor: base,
          cache: InMemoryRepositoryCache(),
          dataSource: dataSource,
          attachmentPicker: MockAttachmentPickerDataSource(),
        );
        addTearDown(noteRepository.dispose);

        return NoteEditorBloc(noteRepository);
      },
      act: (bloc) => dispatchTwiceWhileHeld(
        bloc,
        const NoteEditorEvent.submitted(request),
        () => heldCreate.complete(NoteMockModels.task),
      ),
      expect: () => [
        const NoteEditorState.loading(),
        NoteEditorState.success(NoteMockModels.task),
      ],
      verify: (_) => verify(() => dataSource.createNote(request)).called(1),
    );
  });
}
