import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:starter/features/task/domain/task_data_source.dart';
import 'package:starter/features/task/domain/task_repository.dart';
import 'package:starter/features/task/model/task.dart';
import 'package:starter/features/task/ui/search/bloc/tasks_search_bloc.dart';
import 'package:starter_test_support/dispatch_twice_while_held.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/data/model/paginated_list_items.dart';
import 'package:starter_toolkit/data/repository_executor/raw_repository_executor.dart';
import 'package:starter_toolkit/data/repository_executor/repository_executor_extensions.dart';
import 'package:starter_toolkit/utils/bloc/bloc_load_state.dart';
import 'package:starter_toolkit/utils/bloc/paginated_data.dart';

import '../model/task_mock_models.dart';

class MockTaskRepository extends Mock implements TaskRepository {}

class MockTaskDataSource extends Mock implements TaskDataSource {}

PaginatedListItems<Task> _page(List<Task> tasks, {int countPages = 1}) =>
    PaginatedListItems(
      pageLimit: 2,
      countItems: 3,
      countPages: countPages,
      elements: tasks,
    );

// The debounce plus a margin for the answer.
const typingPause = Duration(milliseconds: 350);

void main() {
  late MockTaskRepository repository;

  setUp(() {
    repository = MockTaskRepository();
    when(
      () => repository.changes,
    ).thenAnswer((_) => const Stream<void>.empty());
  });

  const query = 'Task';
  const exception = ServerException(statusCode: 500);
  final firstPage = _page([
    TaskMockModels.task1,
    TaskMockModels.task2,
  ], countPages: 2);
  final secondPage = _page([TaskMockModels.task3], countPages: 2);
  final firstPageData = PaginatedData.fromApi(firstPage);

  test(
    'initial state is idle with no query and no recent queries',
    () => expect(TasksSearchBloc(repository).state, const TasksSearchState()),
  );

  group('on queryChanged() event', () {
    blocTest<TasksSearchBloc, TasksSearchState>(
      'emits suggestions for the trimmed query',
      build: () {
        when(
          () => repository.searchTasks(query, page: 1),
        ).thenAnswer((_) async => firstPage);

        return TasksSearchBloc(repository);
      },
      act: (bloc) => bloc.add(const TasksSearchEvent.queryChanged('  Task  ')),
      wait: typingPause,
      expect: () => [
        const TasksSearchState(query: query),
        TasksSearchState(
          query: query,
          status: TasksSearchStatus.suggestions(
            tasks: firstPage.elements,
            query: query,
          ),
        ),
      ],
      verify: (_) =>
          verify(() => repository.searchTasks(query, page: 1)).called(1),
    );

    blocTest<TasksSearchBloc, TasksSearchState>(
      'returns to idle without searching when the query is blank',
      build: () => TasksSearchBloc(repository),
      seed: () => TasksSearchState(
        query: query,
        status: TasksSearchStatus.suggestions(
          tasks: firstPage.elements,
          query: query,
        ),
      ),
      act: (bloc) => bloc.add(const TasksSearchEvent.queryChanged('   ')),
      wait: typingPause,
      expect: () => [const TasksSearchState()],
      verify: (_) => verifyNever(
        () => repository.searchTasks(any(), page: any(named: 'page')),
      ),
    );

    final staleResponse = Completer<PaginatedListItems<Task>>();

    blocTest<TasksSearchBloc, TasksSearchState>(
      'drops the result of a query superseded by a newer one',
      build: () {
        when(
          () => repository.searchTasks('Ta', page: 1),
        ).thenAnswer((_) => staleResponse.future);
        when(
          () => repository.searchTasks(query, page: 1),
        ).thenAnswer((_) async => firstPage);

        return TasksSearchBloc(repository);
      },
      act: (bloc) async {
        bloc.add(const TasksSearchEvent.queryChanged('Ta'));
        await Future<void>.delayed(typingPause);
        bloc.add(const TasksSearchEvent.queryChanged(query));
        await Future<void>.delayed(typingPause);
        staleResponse.complete(secondPage);
        await pumpEventQueue();
      },
      expect: () => [
        const TasksSearchState(query: 'Ta'),
        const TasksSearchState(query: query),
        TasksSearchState(
          query: query,
          status: TasksSearchStatus.suggestions(
            tasks: firstPage.elements,
            query: query,
          ),
        ),
      ],
      verify: (_) =>
          verify(() => repository.searchTasks('Ta', page: 1)).called(1),
    );

    blocTest<TasksSearchBloc, TasksSearchState>(
      'emits failure when the search throws',
      build: () {
        when(() => repository.searchTasks(query, page: 1)).thenThrow(exception);

        return TasksSearchBloc(repository);
      },
      act: (bloc) => bloc.add(const TasksSearchEvent.queryChanged(query)),
      wait: typingPause,
      expect: () => [
        const TasksSearchState(query: query),
        const TasksSearchState(
          query: query,
          status: TasksSearchStatus.failure(exception),
        ),
      ],
    );

    blocTest<TasksSearchBloc, TasksSearchState>(
      'waits for a pause in typing before searching',
      build: () {
        when(
          () => repository.searchTasks(query, page: 1),
        ).thenAnswer((_) async => firstPage);

        return TasksSearchBloc(repository);
      },
      act: (bloc) async {
        bloc
          ..add(const TasksSearchEvent.queryChanged('T'))
          ..add(const TasksSearchEvent.queryChanged('Ta'))
          ..add(const TasksSearchEvent.queryChanged(query));
        await Future<void>.delayed(typingPause);
      },
      verify: (_) {
        verify(() => repository.searchTasks(query, page: 1)).called(1);
        verifyNever(() => repository.searchTasks('T', page: 1));
        verifyNever(() => repository.searchTasks('Ta', page: 1));
      },
    );
  });

  group('on querySubmitted() event', () {
    blocTest<TasksSearchBloc, TasksSearchState>(
      'emits [loading, results] and records the query as recent',
      build: () {
        when(
          () => repository.searchTasks(query, page: 1),
        ).thenAnswer((_) async => firstPage);

        return TasksSearchBloc(repository);
      },
      act: (bloc) => bloc.add(const TasksSearchEvent.querySubmitted(' Task ')),
      expect: () => [
        const TasksSearchState(
          query: query,
          status: TasksSearchStatus.loading(),
          recentQueries: [query],
        ),
        TasksSearchState(
          query: query,
          status: TasksSearchStatus.results(data: firstPageData, query: query),
          recentQueries: const [query],
        ),
      ],
    );

    blocTest<TasksSearchBloc, TasksSearchState>(
      'ignores a blank query',
      build: () => TasksSearchBloc(repository),
      act: (bloc) => bloc.add(const TasksSearchEvent.querySubmitted('  ')),
      expect: () => <TasksSearchState>[],
      verify: (_) => verifyNever(
        () => repository.searchTasks(any(), page: any(named: 'page')),
      ),
    );

    blocTest<TasksSearchBloc, TasksSearchState>(
      'emits [loading, failure] when the search throws',
      build: () {
        when(() => repository.searchTasks(query, page: 1)).thenThrow(exception);

        return TasksSearchBloc(repository);
      },
      act: (bloc) => bloc.add(const TasksSearchEvent.querySubmitted(query)),
      expect: () => [
        const TasksSearchState(
          query: query,
          status: TasksSearchStatus.loading(),
          recentQueries: [query],
        ),
        const TasksSearchState(
          query: query,
          status: TasksSearchStatus.failure(exception),
          recentQueries: [query],
        ),
      ],
    );

    blocTest<TasksSearchBloc, TasksSearchState>(
      'moves a case-insensitive repeat to the front instead of duplicating it',
      build: () {
        when(
          () => repository.searchTasks('TASK', page: 1),
        ).thenAnswer((_) async => firstPage);

        return TasksSearchBloc(repository);
      },
      seed: () => const TasksSearchState(recentQueries: ['a', 'task', 'b']),
      act: (bloc) => bloc.add(const TasksSearchEvent.querySubmitted('TASK')),
      verify: (bloc) => expect(bloc.state.recentQueries, ['TASK', 'a', 'b']),
    );

    blocTest<TasksSearchBloc, TasksSearchState>(
      'keeps at most five recent queries, newest first',
      build: () {
        when(
          () => repository.searchTasks('f', page: 1),
        ).thenAnswer((_) async => firstPage);

        return TasksSearchBloc(repository);
      },
      seed: () =>
          const TasksSearchState(recentQueries: ['a', 'b', 'c', 'd', 'e']),
      act: (bloc) => bloc.add(const TasksSearchEvent.querySubmitted('f')),
      verify: (bloc) =>
          expect(bloc.state.recentQueries, ['f', 'a', 'b', 'c', 'd']),
    );
  });

  group('on refreshed() event', () {
    blocTest<TasksSearchBloc, TasksSearchState>(
      're-runs the current query',
      build: () {
        when(
          () => repository.searchTasks(query, page: 1),
        ).thenAnswer((_) async => firstPage);

        return TasksSearchBloc(repository);
      },
      seed: () => const TasksSearchState(
        query: query,
        status: TasksSearchStatus.failure(exception),
        recentQueries: [query],
      ),
      act: (bloc) => bloc.add(const TasksSearchEvent.refreshed()),
      expect: () => [
        const TasksSearchState(
          query: query,
          status: TasksSearchStatus.loading(),
          recentQueries: [query],
        ),
        TasksSearchState(
          query: query,
          status: TasksSearchStatus.results(data: firstPageData, query: query),
          recentQueries: const [query],
        ),
      ],
    );

    blocTest<TasksSearchBloc, TasksSearchState>(
      'retries a failed type-ahead with the typed query',
      build: () {
        var calls = 0;
        when(
          () => repository.searchTasks(query, page: 1),
        ).thenAnswer((_) async => calls++ == 0 ? throw exception : firstPage);

        return TasksSearchBloc(repository);
      },
      act: (bloc) async {
        bloc.add(const TasksSearchEvent.queryChanged(query));
        await Future<void>.delayed(typingPause);
        bloc.add(const TasksSearchEvent.refreshed());
      },
      verify: (bloc) {
        expect(bloc.state.status, isA<ResultsTasksSearchStatus>());
        verify(() => repository.searchTasks(query, page: 1)).called(2);
      },
    );

    blocTest<TasksSearchBloc, TasksSearchState>(
      'does nothing when no query was submitted yet',
      build: () => TasksSearchBloc(repository),
      act: (bloc) => bloc.add(const TasksSearchEvent.refreshed()),
      expect: () => <TasksSearchState>[],
      verify: (_) => verifyNever(
        () => repository.searchTasks(any(), page: any(named: 'page')),
      ),
    );
  });

  group('on loadMoreRequested() event', () {
    test(
      'asks for the next page of a list that replaced a loading one',
      () async {
        final stalePage = Completer<PaginatedListItems<Task>>();
        when(
          () => repository.searchTasks(any(), page: 2),
        ).thenAnswer((_) => stalePage.future);
        when(
          () => repository.searchTasks(any(), page: 1),
        ).thenAnswer((_) async => firstPage);
        final bloc = TasksSearchBloc(repository)
          ..add(const TasksSearchEvent.querySubmitted(query));
        await pumpEventQueue();
        bloc.add(const TasksSearchEvent.loadMoreRequested());
        await pumpEventQueue();
        bloc.add(const TasksSearchEvent.querySubmitted('other'));
        await pumpEventQueue();

        bloc.add(const TasksSearchEvent.loadMoreRequested());
        await pumpEventQueue();

        verify(() => repository.searchTasks('other', page: 2)).called(1);
        stalePage.complete(secondPage);
        await bloc.close();
      },
    );

    final resultsState = TasksSearchState(
      query: query,
      status: TasksSearchStatus.results(data: firstPageData, query: query),
      recentQueries: const [query],
    );

    blocTest<TasksSearchBloc, TasksSearchState>(
      'appends the next page and marks load-more as loaded',
      build: () {
        when(
          () => repository.searchTasks(query, page: 2),
        ).thenAnswer((_) async => secondPage);

        return TasksSearchBloc(repository);
      },
      seed: () => resultsState,
      act: (bloc) => bloc.add(const TasksSearchEvent.loadMoreRequested()),
      expect: () => [
        resultsState.copyWith(
          status: TasksSearchStatus.results(
            data: firstPageData,
            query: query,
            loadMoreState: BlocLoadState.loading,
          ),
        ),
        isA<TasksSearchState>().having(
          (state) => state.status,
          'status',
          isA<ResultsTasksSearchStatus>()
              .having(
                (status) => status.data.items,
                'items',
                TaskMockModels.allTasks,
              )
              .having((status) => status.data.page, 'page', 2)
              .having((status) => status.data.canLoadMore, 'canLoadMore', false)
              .having(
                (status) => status.loadMoreState,
                'loadMoreState',
                BlocLoadState.loaded,
              ),
        ),
      ],
      verify: (_) =>
          verify(() => repository.searchTasks(query, page: 2)).called(1),
    );

    blocTest<TasksSearchBloc, TasksSearchState>(
      'keeps loaded items and stores the exception when the page throws',
      build: () {
        when(() => repository.searchTasks(query, page: 2)).thenThrow(exception);

        return TasksSearchBloc(repository);
      },
      seed: () => resultsState,
      act: (bloc) => bloc.add(const TasksSearchEvent.loadMoreRequested()),
      expect: () => [
        resultsState.copyWith(
          status: TasksSearchStatus.results(
            data: firstPageData,
            query: query,
            loadMoreState: BlocLoadState.loading,
          ),
        ),
        resultsState.copyWith(
          status: TasksSearchStatus.results(
            data: firstPageData,
            query: query,
            loadMoreState: BlocLoadState.failure,
            loadMoreException: exception,
          ),
        ),
      ],
    );

    blocTest<TasksSearchBloc, TasksSearchState>(
      'clears the stored exception when a failed load-more is retried',
      build: () {
        when(
          () => repository.searchTasks(query, page: 2),
        ).thenAnswer((_) async => secondPage);

        return TasksSearchBloc(repository);
      },
      seed: () => resultsState.copyWith(
        status: TasksSearchStatus.results(
          data: firstPageData,
          query: query,
          loadMoreState: BlocLoadState.failure,
          loadMoreException: exception,
        ),
      ),
      act: (bloc) => bloc.add(const TasksSearchEvent.loadMoreRequested()),
      expect: () => [
        resultsState.copyWith(
          status: TasksSearchStatus.results(
            data: firstPageData,
            query: query,
            loadMoreState: BlocLoadState.loading,
          ),
        ),
        isA<TasksSearchState>().having(
          (state) => state.status,
          'status',
          isA<ResultsTasksSearchStatus>()
              .having(
                (status) => status.data.items,
                'items',
                TaskMockModels.allTasks,
              )
              .having(
                (status) => status.loadMoreException,
                'loadMoreException',
                isNull,
              ),
        ),
      ],
    );

    blocTest<TasksSearchBloc, TasksSearchState>(
      'does nothing on the last page',
      build: () => TasksSearchBloc(repository),
      seed: () => TasksSearchState(
        query: query,
        status: TasksSearchStatus.results(
          data: PaginatedData.fromApi(_page(TaskMockModels.allTasks)),
          query: query,
        ),
      ),
      act: (bloc) => bloc.add(const TasksSearchEvent.loadMoreRequested()),
      expect: () => <TasksSearchState>[],
      verify: (_) => verifyNever(
        () => repository.searchTasks(any(), page: any(named: 'page')),
      ),
    );

    blocTest<TasksSearchBloc, TasksSearchState>(
      'does nothing while showing suggestions',
      build: () => TasksSearchBloc(repository),
      seed: () => TasksSearchState(
        status: TasksSearchStatus.suggestions(
          tasks: firstPage.elements,
          query: query,
        ),
      ),
      act: (bloc) => bloc.add(const TasksSearchEvent.loadMoreRequested()),
      expect: () => <TasksSearchState>[],
    );

    late MockTaskDataSource dataSource;
    late Completer<PaginatedListItems<Task>> heldPage;

    blocTest<TasksSearchBloc, TasksSearchState>(
      'drops a second load-more while the first is pending',
      build: () {
        dataSource = MockTaskDataSource();
        heldPage = Completer<PaginatedListItems<Task>>();
        when(
          () => dataSource.searchTasks(query, page: 2),
        ).thenAnswer((_) => heldPage.future);

        return TasksSearchBloc(
          TaskRepository(
            const RawRepositoryExecutor().withErrorHandling(),
            dataSource,
          ),
        );
      },
      seed: () => resultsState,
      act: (bloc) => dispatchTwiceWhileHeld(
        bloc,
        const TasksSearchEvent.loadMoreRequested(),
        () => heldPage.complete(secondPage),
      ),
      expect: () => [
        resultsState.copyWith(
          status: TasksSearchStatus.results(
            data: firstPageData,
            query: query,
            loadMoreState: BlocLoadState.loading,
          ),
        ),
        isA<TasksSearchState>().having(
          (state) => state.status,
          'status',
          isA<ResultsTasksSearchStatus>()
              .having(
                (status) => status.data.items,
                'items',
                TaskMockModels.allTasks,
              )
              .having(
                (status) => status.loadMoreState,
                'loadMoreState',
                BlocLoadState.loaded,
              ),
        ),
      ],
      verify: (_) =>
          verify(() => dataSource.searchTasks(query, page: 2)).called(1),
    );
  });

  group('answers that arrive after a newer search', () {
    late Completer<PaginatedListItems<Task>> held;

    setUp(() => held = Completer<PaginatedListItems<Task>>());

    blocTest<TasksSearchBloc, TasksSearchState>(
      'a load-more page does not land on a newly submitted search',
      build: () {
        when(
          () => repository.searchTasks(query, page: 2),
        ).thenAnswer((_) => held.future);
        when(
          () => repository.searchTasks('Code', page: 1),
        ).thenAnswer((_) async => _page([TaskMockModels.task2]));

        return TasksSearchBloc(repository);
      },
      seed: () => TasksSearchState(
        query: query,
        status: TasksSearchStatus.results(data: firstPageData, query: query),
      ),
      act: (bloc) async {
        bloc.add(const TasksSearchEvent.loadMoreRequested());
        await pumpEventQueue();
        bloc.add(const TasksSearchEvent.querySubmitted('Code'));
        await pumpEventQueue();
        held.complete(secondPage);
        await pumpEventQueue();
      },
      verify: (bloc) => expect(
        bloc.state.status,
        isA<ResultsTasksSearchStatus>()
            .having((status) => status.query, 'query', 'Code')
            .having((status) => status.data.items, 'items', [
              TaskMockModels.task2,
            ]),
      ),
    );

    blocTest<TasksSearchBloc, TasksSearchState>(
      'a type-ahead answer does not replace submitted results',
      build: () {
        when(
          () => repository.searchTasks(query, page: 1),
        ).thenAnswer((_) => held.future);

        return TasksSearchBloc(repository);
      },
      act: (bloc) async {
        bloc.add(const TasksSearchEvent.queryChanged(query));
        await Future<void>.delayed(typingPause);
        when(
          () => repository.searchTasks(query, page: 1),
        ).thenAnswer((_) async => firstPage);
        bloc.add(const TasksSearchEvent.querySubmitted(query));
        await pumpEventQueue();
        held.complete(secondPage);
        await pumpEventQueue();
      },
      verify: (bloc) => expect(
        bloc.state.status,
        TasksSearchStatus.results(data: firstPageData, query: query),
      ),
    );

    blocTest<TasksSearchBloc, TasksSearchState>(
      'a submitted search does not come back after the field is cleared',
      build: () {
        when(
          () => repository.searchTasks(query, page: 1),
        ).thenAnswer((_) => held.future);

        return TasksSearchBloc(repository);
      },
      act: (bloc) async {
        bloc.add(const TasksSearchEvent.querySubmitted(query));
        await pumpEventQueue();
        bloc.add(const TasksSearchEvent.queryChanged(''));
        await Future<void>.delayed(typingPause);
        held.complete(firstPage);
        await pumpEventQueue();
      },
      verify: (bloc) =>
          expect(bloc.state.status, const TasksSearchStatus.idle()),
    );
  });

  group('on repository changes', () {
    late StreamController<void> changes;

    setUp(() {
      changes = StreamController<void>.broadcast();
      when(() => repository.changes).thenAnswer((_) => changes.stream);
    });

    tearDown(() => changes.close());

    blocTest<TasksSearchBloc, TasksSearchState>(
      'reloads the suggestions for the typed query',
      build: () {
        when(
          () => repository.searchTasks(query, page: 1),
        ).thenAnswer((_) async => secondPage);

        return TasksSearchBloc(repository);
      },
      seed: () => TasksSearchState(
        query: query,
        status: TasksSearchStatus.suggestions(
          tasks: firstPage.elements,
          query: query,
        ),
      ),
      act: (_) => changes.add(null),
      wait: typingPause,
      expect: () => [
        TasksSearchState(
          query: query,
          status: TasksSearchStatus.suggestions(
            tasks: secondPage.elements,
            query: query,
          ),
        ),
      ],
    );
  });

  blocTest<TasksSearchBloc, TasksSearchState>(
    'recentCleared() empties the recent queries',
    build: () => TasksSearchBloc(repository),
    seed: () => const TasksSearchState(recentQueries: ['a', 'b']),
    act: (bloc) => bloc.add(const TasksSearchEvent.recentCleared()),
    expect: () => [const TasksSearchState()],
  );
}
