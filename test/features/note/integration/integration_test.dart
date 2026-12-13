import 'package:flutter_test/flutter_test.dart';
import 'package:starter/features/note/data/mock/mock_attachment_picker_data_source.dart';
import 'package:starter/features/note/data/mock/mock_note_data_source.dart';
import 'package:starter/features/note/data/mock/mock_note_scenarios.dart';
import 'package:starter/features/note/domain/note_data_source.dart';
import 'package:starter/features/note/domain/note_repository.dart';
import 'package:starter/features/note/model/link_preview.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_attachment.dart';
import 'package:starter/features/note/model/note_create_request.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter/features/note/model/picked_attachment.dart';
import 'package:starter/features/note/ui/feed/bloc/notes_feed_bloc.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/data/mock/mock_network_behavior.dart';
import 'package:starter_toolkit/data/model/paginated_list_items.dart';
import 'package:starter_toolkit/data/repository_cache/in_memory_repository_cache.dart';
import 'package:starter_toolkit/data/repository_executor/raw_repository_executor.dart';
import 'package:starter_toolkit/data/repository_executor/repository_executor_extensions.dart';
import 'package:starter_toolkit/utils/bloc/bloc_load_state.dart';

class _ThrowingNoteDataSource implements NoteDataSource {
  const _ThrowingNoteDataSource();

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

void main() {
  NoteRepository buildRepository([NoteDataSource? dataSource]) {
    final base = const RawRepositoryExecutor().withErrorHandling();
    final repository = NoteRepository(
      readExecutor: base,
      writeExecutor: base,
      cache: InMemoryRepositoryCache(),
      dataSource:
          dataSource ?? MockNoteDataSource(const MockNetworkBehavior.instant()),
      attachmentPicker: MockAttachmentPickerDataSource(),
    );
    addTearDown(repository.dispose);

    return repository;
  }

  NotesFeedBloc buildFeed(NoteRepository repository) {
    final bloc = NotesFeedBloc(repository);
    addTearDown(bloc.close);

    return bloc;
  }

  Future<NotesFeedState> settled(NotesFeedBloc bloc) => bloc.stream.firstWhere(
    (state) => switch (state.status) {
      LoadingNotesFeedStatus() => false,
      ResultsNotesFeedStatus(:final loadMoreState) =>
        loadMoreState != BlocLoadState.loading,
      FailureNotesFeedStatus() => true,
    },
  );

  group('feed flow', () {
    test('page 1 is full, can load more, and page 2 merges', () async {
      final bloc = buildFeed(buildRepository());

      bloc.add(const NotesFeedEvent.requested());
      final firstPage = (await settled(bloc)).status;

      expect(firstPage, isA<ResultsNotesFeedStatus>());
      final firstData = (firstPage as ResultsNotesFeedStatus).data;
      expect(firstData.items, hasLength(MockNoteScenarios.pageSize));
      expect(firstData.canLoadMore, isTrue);

      bloc.add(const NotesFeedEvent.loadMoreRequested());
      final merged = (await settled(bloc)).status as ResultsNotesFeedStatus;

      expect(merged.loadMoreState, BlocLoadState.loaded);
      expect(merged.data.items, hasLength(MockNoteScenarios.pageSize * 2));
      expect(merged.data.items.take(firstData.length), firstData.items);
    });

    test('a failing data source ends in failure with the exception', () async {
      final bloc = buildFeed(buildRepository(const _ThrowingNoteDataSource()));

      bloc.add(const NotesFeedEvent.requested());
      final state = await settled(bloc);

      expect(
        state.status,
        isA<FailureNotesFeedStatus>().having(
          (failure) => failure.exception,
          'exception',
          isA<NoInternetException>(),
        ),
      );
    });

    test('the broken-page sentinel fails load-more and keeps page 1', () async {
      final bloc = buildFeed(buildRepository());

      bloc.add(
        const NotesFeedEvent.queryChanged(
          MockNoteScenarios.brokenSecondPageQuery,
        ),
      );
      final firstPage = (await settled(bloc)).status as ResultsNotesFeedStatus;
      bloc.add(const NotesFeedEvent.loadMoreRequested());
      final failed = (await settled(bloc)).status as ResultsNotesFeedStatus;

      expect(failed.loadMoreState, BlocLoadState.failure);
      expect(failed.loadMoreException, isA<ServerException>());
      expect(failed.data, firstPage.data);
    });

    test('the kind filter keeps only that kind', () async {
      final bloc = buildFeed(buildRepository());

      bloc.add(const NotesFeedEvent.kindFilterChanged(NoteKind.checklist));
      final state = (await settled(bloc)).status as ResultsNotesFeedStatus;

      expect(state.data.items, isNotEmpty);
      expect(state.data.items, everyElement(isA<ChecklistNote>()));
    });

    test('a note created elsewhere shows up first after a refresh', () async {
      final repository = buildRepository();
      final bloc = buildFeed(repository);
      bloc.add(const NotesFeedEvent.requested());
      await settled(bloc);

      final next = settled(bloc);
      final created = await repository.createNote(
        const NoteCreateRequest.task(title: 'From another screen'),
      );
      final refreshed = (await next).status as ResultsNotesFeedStatus;

      expect(refreshed.data.items.first, created);
    });
  });

  group('seed', () {
    test('page 1 is full and every kind is in the seed', () async {
      final repository = buildRepository();

      final firstPage = await repository.getNotes(page: 1);

      expect(firstPage.elements, hasLength(MockNoteScenarios.pageSize));
      expect(firstPage.countPages, greaterThan(1));
      expect(
        MockNoteScenarios.seed().map((note) => note.kind).toSet(),
        NoteKind.values.toSet(),
      );
    });

    test('filters by kind and query', () async {
      final repository = buildRepository();

      final links = await repository.getNotes(page: 1, kind: NoteKind.link);
      final matches = await repository.getNotes(page: 1, query: 'PASSPORT');

      expect(links.elements, isNotEmpty);
      expect(links.elements, everyElement(isA<LinkNote>()));
      expect(matches.elements.map((note) => note.title), [
        contains('passport'),
      ]);
    });
  });

  group('create flow', () {
    final requests = <NoteCreateRequest, TypeMatcher<Note>>{
      const NoteCreateRequest.task(title: 'Flow task'): isA<TaskNote>(),
      NoteCreateRequest.event(
        title: 'Flow event',
        startsAt: DateTime(2030, 5, 10, 9),
        endsAt: DateTime(2030, 5, 10, 10),
      ): isA<EventNote>(),
      NoteCreateRequest.memory(
        title: 'Flow memory',
        text: 'A good day',
        happenedOn: DateTime(2030, 5, 10),
      ): isA<MemoryNote>(),
      const NoteCreateRequest.checklist(
        title: 'Flow checklist',
        items: ['Milk', ' ', 'Bread'],
      ): isA<ChecklistNote>(),
      const NoteCreateRequest.link(
        title: 'Flow link',
        url: 'https://www.example.com/a',
      ): isA<LinkNote>(),
    };

    requests.forEach(
      (request, variant) => test(
        '${request.title} comes back as its variant, first on page 1',
        () async {
          final repository = buildRepository();

          final created = await repository.createNote(request);

          expect(
            created,
            variant.having((note) => note.title, 'title', request.title),
          );
          final firstPage = await repository.getNotes(page: 1);
          expect(firstPage.elements.first, created);
        },
      ),
    );

    test('a checklist drops blank lines; a link gets a preview', () async {
      final repository = buildRepository();

      final checklist = await repository.createNote(requests.keys.elementAt(3));
      final link = await repository.createNote(requests.keys.last);

      expect((checklist as ChecklistNote).items.map((item) => item.text), [
        'Milk',
        'Bread',
      ]);
      expect((link as LinkNote).preview?.host, 'example.com');
    });
  });

  group('change flow', () {
    test('setTaskDone marks the task done', () async {
      final repository = buildRepository();
      final task = await repository.createNote(
        const NoteCreateRequest.task(title: 'Flow task'),
      );

      final done = await repository.setTaskDone(task.id, isDone: true);

      expect((done as TaskNote).isDone, isTrue);
      expect((await repository.getNotes(page: 1)).elements.first, done);
    });

    test('setChecklistItemDone checks one item', () async {
      final repository = buildRepository();
      final checklist =
          await repository.createNote(
                const NoteCreateRequest.checklist(
                  title: 'Flow',
                  items: ['A', 'B'],
                ),
              )
              as ChecklistNote;

      final updated = await repository.setChecklistItemDone(
        checklist.id,
        checklist.items.first.id,
        isDone: true,
      );

      expect((updated as ChecklistNote).doneCount, 1);
    });

    test('setTaskDone on a missing id surfaces the backend 404', () {
      final repository = buildRepository();

      expect(
        repository.setTaskDone('missing-id', isDone: true),
        throwsA(
          isA<ServerException>().having(
            (exception) => exception.statusCode,
            'statusCode',
            404,
          ),
        ),
      );
    });

    test('deleteNote removes the note', () async {
      final repository = buildRepository();
      final target = (await repository.getNotes(page: 1)).elements.first;

      await repository.deleteNote(target.id);

      final firstPage = await repository.getNotes(page: 1);
      expect(
        firstPage.elements.map((note) => note.id),
        isNot(contains(target.id)),
      );
    });
  });
}
