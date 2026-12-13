import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:starter/features/note/data/mock/mock_attachment_picker_data_source.dart';
import 'package:starter/features/note/domain/note_data_source.dart';
import 'package:starter/features/note/domain/note_repository.dart';
import 'package:starter/features/note/model/link_preview.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_action.dart';
import 'package:starter/features/note/ui/details/bloc/note_details_bloc.dart';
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

  setUp(() => repository = _MockNoteRepository());

  const exception = NoInternetException();
  final task = NoteMockModels.task;
  final doneTask = task.copyWith(isDone: true);
  final checklist = NoteMockModels.checklist;
  final link = NoteMockModels.link;
  const freshPreview = LinkPreview(title: 'Fresh', host: 'example.com');

  NoteDetailsState working(Note note, [NoteAction? action]) => NoteDetailsState(
    note: note,
    status: NoteDetailsStatus.working(action: action),
  );

  NoteDetailsState failed(Note note) => NoteDetailsState(
    note: note,
    status: const NoteDetailsStatus.failure(exception),
  );

  test(
    'initial state is idle with no note',
    () => expect(NoteDetailsBloc(repository).state, const NoteDetailsState()),
  );

  blocTest<NoteDetailsBloc, NoteDetailsState>(
    'opened() shows the note, idle',
    build: () => NoteDetailsBloc(repository),
    act: (bloc) => bloc.add(NoteDetailsEvent.opened(task)),
    expect: () => [NoteDetailsState(note: task)],
  );

  group('on completionChanged() event', () {
    blocTest<NoteDetailsBloc, NoteDetailsState>(
      'emits [working(complete), idle with the done task]',
      build: () {
        when(
          () => repository.setTaskDone(task.id, isDone: true),
        ).thenAnswer((_) async => doneTask);

        return NoteDetailsBloc(repository);
      },
      seed: () => NoteDetailsState(note: task),
      act: (bloc) =>
          bloc.add(NoteDetailsEvent.completionChanged(task.id, isDone: true)),
      expect: () => [
        working(task, NoteAction.complete),
        NoteDetailsState(note: doneTask),
      ],
    );

    blocTest<NoteDetailsBloc, NoteDetailsState>(
      'reopening runs as the reopen action',
      build: () {
        when(
          () => repository.setTaskDone(task.id, isDone: false),
        ).thenAnswer((_) async => task);

        return NoteDetailsBloc(repository);
      },
      seed: () => NoteDetailsState(note: doneTask),
      act: (bloc) =>
          bloc.add(NoteDetailsEvent.completionChanged(task.id, isDone: false)),
      expect: () => [
        working(doneTask, NoteAction.reopen),
        NoteDetailsState(note: task),
      ],
    );

    blocTest<NoteDetailsBloc, NoteDetailsState>(
      'a failure keeps the note unchanged',
      build: () {
        when(
          () => repository.setTaskDone(task.id, isDone: true),
        ).thenThrow(exception);

        return NoteDetailsBloc(repository);
      },
      seed: () => NoteDetailsState(note: task),
      act: (bloc) =>
          bloc.add(NoteDetailsEvent.completionChanged(task.id, isDone: true)),
      expect: () => [working(task, NoteAction.complete), failed(task)],
    );
  });

  group('on checklistItemToggled() event', () {
    final updated = checklist.copyWith(
      items: checklist.items
          .map((item) => item.id == 'i3' ? item.copyWith(isDone: true) : item)
          .toList(),
    );

    blocTest<NoteDetailsBloc, NoteDetailsState>(
      'emits [working, idle with the new progress]',
      build: () {
        when(
          () =>
              repository.setChecklistItemDone(checklist.id, 'i3', isDone: true),
        ).thenAnswer((_) async => updated);

        return NoteDetailsBloc(repository);
      },
      seed: () => NoteDetailsState(note: checklist),
      act: (bloc) => bloc.add(
        NoteDetailsEvent.checklistItemToggled(checklist.id, 'i3', isDone: true),
      ),
      expect: () => [working(checklist), NoteDetailsState(note: updated)],
      verify: (bloc) =>
          expect((bloc.state.note! as ChecklistNote).progress, 0.75),
    );

    blocTest<NoteDetailsBloc, NoteDetailsState>(
      'a failure keeps the checklist unchanged',
      build: () {
        when(
          () =>
              repository.setChecklistItemDone(checklist.id, 'i3', isDone: true),
        ).thenThrow(exception);

        return NoteDetailsBloc(repository);
      },
      seed: () => NoteDetailsState(note: checklist),
      act: (bloc) => bloc.add(
        NoteDetailsEvent.checklistItemToggled(checklist.id, 'i3', isDone: true),
      ),
      expect: () => [working(checklist), failed(checklist)],
    );
  });

  group('on previewRefreshed() event', () {
    blocTest<NoteDetailsBloc, NoteDetailsState>(
      'emits [working(refreshPreview), idle with the fresh preview]',
      build: () {
        when(
          () => repository.refreshLinkPreview(link.url),
        ).thenAnswer((_) async => freshPreview);

        return NoteDetailsBloc(repository);
      },
      seed: () => NoteDetailsState(note: link),
      act: (bloc) => bloc.add(NoteDetailsEvent.previewRefreshed(link.id)),
      expect: () => [
        working(link, NoteAction.refreshPreview),
        NoteDetailsState(note: link.copyWith(preview: freshPreview)),
      ],
      verify: (_) =>
          verify(() => repository.refreshLinkPreview(link.url)).called(1),
    );

    blocTest<NoteDetailsBloc, NoteDetailsState>(
      'a failure keeps the old preview',
      build: () {
        when(
          () => repository.refreshLinkPreview(link.url),
        ).thenThrow(exception);

        return NoteDetailsBloc(repository);
      },
      seed: () => NoteDetailsState(note: link),
      act: (bloc) => bloc.add(NoteDetailsEvent.previewRefreshed(link.id)),
      expect: () => [working(link, NoteAction.refreshPreview), failed(link)],
    );

    blocTest<NoteDetailsBloc, NoteDetailsState>(
      'does nothing when the shown note is not that link',
      build: () => NoteDetailsBloc(repository),
      seed: () => NoteDetailsState(note: task),
      act: (bloc) => bloc.add(NoteDetailsEvent.previewRefreshed(link.id)),
      expect: () => <NoteDetailsState>[],
      verify: (_) => verifyNever(() => repository.refreshLinkPreview(any())),
    );

    test('a refresh fetches the preview again past the cache', () async {
      final dataSource = _MockNoteDataSource();
      when(
        () => dataSource.getLinkPreview(link.url),
      ).thenAnswer((_) async => freshPreview);
      final base = const RawRepositoryExecutor().withErrorHandling();
      final cachedRepository = NoteRepository(
        readExecutor: base,
        writeExecutor: base,
        cache: InMemoryRepositoryCache(),
        dataSource: dataSource,
        attachmentPicker: MockAttachmentPickerDataSource(),
      );
      addTearDown(cachedRepository.dispose);
      final bloc = NoteDetailsBloc(cachedRepository)
        ..add(NoteDetailsEvent.opened(link));
      addTearDown(bloc.close);
      await cachedRepository.getLinkPreview(link.url);

      bloc.add(NoteDetailsEvent.previewRefreshed(link.id));
      await bloc.stream.firstWhere((state) => !state.isWorking);

      verify(() => dataSource.getLinkPreview(link.url)).called(2);
    });
  });

  group('on deleted() event', () {
    blocTest<NoteDetailsBloc, NoteDetailsState>(
      'emits [working(delete), deleted]',
      build: () {
        when(() => repository.deleteNote(task.id)).thenAnswer((_) async {});

        return NoteDetailsBloc(repository);
      },
      seed: () => NoteDetailsState(note: task),
      act: (bloc) => bloc.add(NoteDetailsEvent.deleted(task.id)),
      expect: () => [
        working(task, NoteAction.delete),
        NoteDetailsState(note: task, status: const NoteDetailsStatus.deleted()),
      ],
    );

    blocTest<NoteDetailsBloc, NoteDetailsState>(
      'a failure keeps the note',
      build: () {
        when(() => repository.deleteNote(task.id)).thenThrow(exception);

        return NoteDetailsBloc(repository);
      },
      seed: () => NoteDetailsState(note: task),
      act: (bloc) => bloc.add(NoteDetailsEvent.deleted(task.id)),
      expect: () => [working(task, NoteAction.delete), failed(task)],
    );
  });

  group('double dispatch', () {
    late _MockNoteDataSource dataSource;

    NoteDetailsBloc buildOverDataSource() {
      final base = const RawRepositoryExecutor().withErrorHandling();

      return NoteDetailsBloc(
        NoteRepository(
          readExecutor: base,
          writeExecutor: base,
          cache: InMemoryRepositoryCache(),
          dataSource: dataSource,
          attachmentPicker: MockAttachmentPickerDataSource(),
        ),
      );
    }

    setUp(() => dataSource = _MockNoteDataSource());

    late Completer<void> heldDelete;

    blocTest<NoteDetailsBloc, NoteDetailsState>(
      'drops a second delete while the first is pending',
      build: () {
        heldDelete = Completer<void>();
        when(
          () => dataSource.deleteNote(task.id),
        ).thenAnswer((_) => heldDelete.future);

        return buildOverDataSource();
      },
      seed: () => NoteDetailsState(note: task),
      act: (bloc) => dispatchTwiceWhileHeld(
        bloc,
        NoteDetailsEvent.deleted(task.id),
        heldDelete.complete,
      ),
      expect: () => [
        working(task, NoteAction.delete),
        NoteDetailsState(note: task, status: const NoteDetailsStatus.deleted()),
      ],
      verify: (_) => verify(() => dataSource.deleteNote(task.id)).called(1),
    );

    late Completer<Note> heldCompletion;

    blocTest<NoteDetailsBloc, NoteDetailsState>(
      'drops a second completion while the first is pending',
      build: () {
        heldCompletion = Completer<Note>();
        when(
          () => dataSource.setTaskDone(task.id, isDone: true),
        ).thenAnswer((_) => heldCompletion.future);

        return buildOverDataSource();
      },
      seed: () => NoteDetailsState(note: task),
      act: (bloc) => dispatchTwiceWhileHeld(
        bloc,
        NoteDetailsEvent.completionChanged(task.id, isDone: true),
        () => heldCompletion.complete(doneTask),
      ),
      expect: () => [
        working(task, NoteAction.complete),
        NoteDetailsState(note: doneTask),
      ],
      verify: (_) =>
          verify(() => dataSource.setTaskDone(task.id, isDone: true)).called(1),
    );
  });

  group('state helpers', () {
    test('isWorking is true only while an action runs', () {
      expect(working(task).isWorking, isTrue);
      expect(NoteDetailsState(note: task).isWorking, isFalse);
      expect(failed(task).isWorking, isFalse);
    });

    test('isRunning names the running action', () {
      final deleting = working(task, NoteAction.delete);

      expect(deleting.isRunning(NoteAction.delete), isTrue);
      expect(deleting.isRunning(NoteAction.complete), isFalse);
    });
  });
}
