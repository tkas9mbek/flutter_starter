import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:starter/features/note/domain/note_repository.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter/features/note/ui/feed/bloc/notes_feed_bloc.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/data/model/paginated_list_items.dart';
import 'package:starter_toolkit/utils/bloc/bloc_load_state.dart';
import 'package:starter_toolkit/utils/bloc/paginated_data.dart';

import '../model/note_mock_models.dart';

class _MockNoteRepository extends Mock implements NoteRepository {}

PaginatedListItems<Note> _page(List<Note> notes, {int countPages = 2}) =>
    PaginatedListItems(
      pageLimit: 3,
      countItems: 6,
      countPages: countPages,
      elements: notes,
    );

void main() {
  late _MockNoteRepository repository;
  late StreamController<void> changes;

  setUp(() {
    repository = _MockNoteRepository();
    changes = StreamController<void>.broadcast();
    addTearDown(changes.close);
    when(() => repository.changes).thenAnswer((_) => changes.stream);
  });

  const exception = NoInternetException();
  final firstPage = _page(NoteMockModels.all.take(3).toList());
  final secondPage = _page(NoteMockModels.all.skip(3).toList());
  final firstPageData = PaginatedData.fromApi(firstPage);
  final mergedData = firstPageData.merge(PaginatedData.fromApi(secondPage));
  final emptyPage = _page(const [], countPages: 0);

  void stubPage(
    PaginatedListItems<Note> page, {
    int number = 1,
    String query = '',
    NoteKind? kind,
  }) => when(
    () => repository.getNotes(page: number, query: query, kind: kind),
  ).thenAnswer((_) async => page);

  NotesFeedState results(
    PaginatedData<Note> data, {
    String query = '',
    NoteKind? kind,
    BlocLoadState loadMoreState = BlocLoadState.loaded,
    AppException? loadMoreException,
  }) => NotesFeedState(
    query: query,
    kind: kind,
    status: NotesFeedStatus.results(
      data: data,
      loadMoreState: loadMoreState,
      loadMoreException: loadMoreException,
    ),
  );

  test(
    'initial state is loading with no query and no filter',
    () => expect(NotesFeedBloc(repository).state, const NotesFeedState()),
  );

  group('on requested() event', () {
    blocTest<NotesFeedBloc, NotesFeedState>(
      'emits [loading, results] with page 1',
      build: () {
        stubPage(firstPage);

        return NotesFeedBloc(repository);
      },
      act: (bloc) => bloc.add(const NotesFeedEvent.requested()),
      expect: () => [const NotesFeedState(), results(firstPageData)],
    );

    blocTest<NotesFeedBloc, NotesFeedState>(
      'emits results with no items for an empty feed',
      build: () {
        stubPage(emptyPage);

        return NotesFeedBloc(repository);
      },
      act: (bloc) => bloc.add(const NotesFeedEvent.requested()),
      expect: () => [
        const NotesFeedState(),
        results(PaginatedData.fromApi(emptyPage)),
      ],
      verify: (bloc) => expect(
        (bloc.state.status as ResultsNotesFeedStatus).data.isEmpty,
        isTrue,
      ),
    );

    blocTest<NotesFeedBloc, NotesFeedState>(
      'emits [loading, failure] when the repository throws',
      build: () {
        when(
          () => repository.getNotes(page: 1, query: '', kind: null),
        ).thenThrow(exception);

        return NotesFeedBloc(repository);
      },
      act: (bloc) => bloc.add(const NotesFeedEvent.requested()),
      expect: () => [
        const NotesFeedState(),
        const NotesFeedState(status: NotesFeedStatus.failure(exception)),
      ],
    );
  });

  group('on loadMoreRequested() event', () {
    blocTest<NotesFeedBloc, NotesFeedState>(
      'merges page 2 into the loaded items',
      build: () {
        stubPage(secondPage, number: 2);

        return NotesFeedBloc(repository);
      },
      seed: () => results(firstPageData),
      act: (bloc) => bloc.add(const NotesFeedEvent.loadMoreRequested()),
      expect: () => [
        results(firstPageData, loadMoreState: BlocLoadState.loading),
        results(mergedData),
      ],
    );

    blocTest<NotesFeedBloc, NotesFeedState>(
      'does nothing when there is no next page',
      build: () => NotesFeedBloc(repository),
      seed: () => results(PaginatedData.fromApi(_page([], countPages: 1))),
      act: (bloc) => bloc.add(const NotesFeedEvent.loadMoreRequested()),
      expect: () => <NotesFeedState>[],
      verify: (_) => verifyNever(
        () => repository.getNotes(
          page: any(named: 'page'),
          query: any(named: 'query'),
          kind: any(named: 'kind'),
        ),
      ),
    );

    blocTest<NotesFeedBloc, NotesFeedState>(
      'keeps the items and marks load-more failed when page 2 throws',
      build: () {
        when(
          () => repository.getNotes(page: 2, query: '', kind: null),
        ).thenThrow(exception);

        return NotesFeedBloc(repository);
      },
      seed: () => results(firstPageData),
      act: (bloc) => bloc.add(const NotesFeedEvent.loadMoreRequested()),
      expect: () => [
        results(firstPageData, loadMoreState: BlocLoadState.loading),
        results(
          firstPageData,
          loadMoreState: BlocLoadState.failure,
          loadMoreException: exception,
        ),
      ],
    );

    blocTest<NotesFeedBloc, NotesFeedState>(
      'a retry after a failed page clears the failure',
      build: () {
        stubPage(secondPage, number: 2);

        return NotesFeedBloc(repository);
      },
      seed: () => results(
        firstPageData,
        loadMoreState: BlocLoadState.failure,
        loadMoreException: exception,
      ),
      act: (bloc) => bloc.add(const NotesFeedEvent.loadMoreRequested()),
      expect: () => [
        results(firstPageData, loadMoreState: BlocLoadState.loading),
        results(mergedData),
      ],
    );

    final pendingPage = Completer<PaginatedListItems<Note>>();

    blocTest<NotesFeedBloc, NotesFeedState>(
      'a second request while page 2 is loading is dropped',
      build: () {
        when(
          () => repository.getNotes(page: 2, query: '', kind: null),
        ).thenAnswer((_) => pendingPage.future);

        return NotesFeedBloc(repository);
      },
      seed: () => results(firstPageData),
      act: (bloc) async {
        bloc
          ..add(const NotesFeedEvent.loadMoreRequested())
          ..add(const NotesFeedEvent.loadMoreRequested());
        await pumpEventQueue();
        pendingPage.complete(secondPage);
        await pumpEventQueue();
      },
      expect: () => [
        results(firstPageData, loadMoreState: BlocLoadState.loading),
        results(mergedData),
      ],
      verify: (_) => verify(
        () => repository.getNotes(page: 2, query: '', kind: null),
      ).called(1),
    );

    final slowPage = Completer<PaginatedListItems<Note>>();

    blocTest<NotesFeedBloc, NotesFeedState>(
      'drops page 2 when the query changed while it loaded',
      build: () {
        when(
          () => repository.getNotes(page: 2, query: '', kind: null),
        ).thenAnswer((_) => slowPage.future);
        stubPage(firstPage, query: 'snow');

        return NotesFeedBloc(repository);
      },
      seed: () => results(firstPageData),
      act: (bloc) async {
        bloc.add(const NotesFeedEvent.loadMoreRequested());
        await pumpEventQueue();
        bloc.add(const NotesFeedEvent.queryChanged('snow'));
        await pumpEventQueue();
        slowPage.complete(secondPage);
        await pumpEventQueue();
      },
      expect: () => [
        results(firstPageData, loadMoreState: BlocLoadState.loading),
        const NotesFeedState(query: 'snow'),
        results(firstPageData, query: 'snow'),
      ],
    );

    late Completer<PaginatedListItems<Note>> stalePage;

    blocTest<NotesFeedBloc, NotesFeedState>(
      'the new list pages on while a stale page 2 is still loading',
      build: () {
        stalePage = Completer<PaginatedListItems<Note>>();
        when(
          () => repository.getNotes(page: 2, query: '', kind: null),
        ).thenAnswer((_) => stalePage.future);
        stubPage(firstPage, query: 'snow');
        stubPage(secondPage, number: 2, query: 'snow');

        return NotesFeedBloc(repository);
      },
      seed: () => results(firstPageData),
      act: (bloc) async {
        bloc.add(const NotesFeedEvent.loadMoreRequested());
        await pumpEventQueue();
        bloc.add(const NotesFeedEvent.queryChanged('snow'));
        await pumpEventQueue();
        bloc.add(const NotesFeedEvent.loadMoreRequested());
        await pumpEventQueue();
        stalePage.complete(secondPage);
        await pumpEventQueue();
      },
      expect: () => [
        results(firstPageData, loadMoreState: BlocLoadState.loading),
        const NotesFeedState(query: 'snow'),
        results(firstPageData, query: 'snow'),
        results(
          firstPageData,
          query: 'snow',
          loadMoreState: BlocLoadState.loading,
        ),
        results(mergedData, query: 'snow'),
      ],
    );
  });

  group('on refreshed() event', () {
    blocTest<NotesFeedBloc, NotesFeedState>(
      'reloads page 1 without a loading state and lowers refreshing',
      build: () {
        stubPage(secondPage);

        return NotesFeedBloc(repository);
      },
      seed: () => results(mergedData),
      act: (bloc) => bloc
        ..refreshing = true
        ..add(const NotesFeedEvent.refreshed()),
      expect: () => [results(PaginatedData.fromApi(secondPage))],
      verify: (bloc) => expect(bloc.refreshing, isFalse),
    );

    blocTest<NotesFeedBloc, NotesFeedState>(
      'lowers refreshing when the reload fails',
      build: () {
        when(
          () => repository.getNotes(page: 1, query: '', kind: null),
        ).thenThrow(exception);

        return NotesFeedBloc(repository);
      },
      seed: () => results(firstPageData),
      act: (bloc) => bloc
        ..refreshing = true
        ..add(const NotesFeedEvent.refreshed()),
      expect: () => [
        const NotesFeedState(status: NotesFeedStatus.failure(exception)),
      ],
      verify: (bloc) => expect(bloc.refreshing, isFalse),
    );
  });

  group('on queryChanged() event', () {
    final staleResponse = Completer<PaginatedListItems<Note>>();

    blocTest<NotesFeedBloc, NotesFeedState>(
      'emits only the results of the latest query',
      build: () {
        when(
          () => repository.getNotes(page: 1, query: 'sn', kind: null),
        ).thenAnswer((_) => staleResponse.future);
        stubPage(firstPage, query: 'snow');

        return NotesFeedBloc(repository);
      },
      seed: () => results(mergedData),
      act: (bloc) async {
        bloc.add(const NotesFeedEvent.queryChanged('sn'));
        await pumpEventQueue();
        bloc.add(const NotesFeedEvent.queryChanged(' snow '));
        await pumpEventQueue();
        staleResponse.complete(secondPage);
        await pumpEventQueue();
      },
      expect: () => [
        const NotesFeedState(query: 'sn'),
        const NotesFeedState(query: 'snow'),
        results(firstPageData, query: 'snow'),
      ],
    );

    blocTest<NotesFeedBloc, NotesFeedState>(
      'a blank query reloads the unfiltered page 1',
      build: () {
        stubPage(firstPage);

        return NotesFeedBloc(repository);
      },
      seed: () => results(mergedData, query: 'snow'),
      act: (bloc) => bloc.add(const NotesFeedEvent.queryChanged('   ')),
      expect: () => [const NotesFeedState(), results(firstPageData)],
      verify: (_) => verify(
        () => repository.getNotes(page: 1, query: '', kind: null),
      ).called(1),
    );

    blocTest<NotesFeedBloc, NotesFeedState>(
      'an unchanged query does not reload',
      build: () => NotesFeedBloc(repository),
      seed: () => results(firstPageData, query: 'snow'),
      act: (bloc) => bloc.add(const NotesFeedEvent.queryChanged('snow ')),
      expect: () => <NotesFeedState>[],
    );

    late Completer<PaginatedListItems<Note>> heldQueryPage;

    blocTest<NotesFeedBloc, NotesFeedState>(
      'the same query again while its page loads still ends in results',
      build: () {
        heldQueryPage = Completer<PaginatedListItems<Note>>();
        when(
          () => repository.getNotes(page: 1, query: 'snow', kind: null),
        ).thenAnswer((_) => heldQueryPage.future);

        return NotesFeedBloc(repository);
      },
      seed: () => results(firstPageData),
      act: (bloc) async {
        bloc
          ..add(const NotesFeedEvent.queryChanged('snow'))
          ..add(const NotesFeedEvent.queryChanged('snow '));
        await pumpEventQueue();
        heldQueryPage.complete(firstPage);
        await pumpEventQueue();
      },
      expect: () => [
        const NotesFeedState(query: 'snow'),
        results(firstPageData, query: 'snow'),
      ],
    );
  });

  group('on kindFilterChanged() event', () {
    blocTest<NotesFeedBloc, NotesFeedState>(
      'reloads page 1 with the kind and keeps the query',
      build: () {
        stubPage(firstPage, query: 'a', kind: NoteKind.link);

        return NotesFeedBloc(repository);
      },
      seed: () => results(mergedData, query: 'a'),
      act: (bloc) =>
          bloc.add(const NotesFeedEvent.kindFilterChanged(NoteKind.link)),
      expect: () => [
        const NotesFeedState(query: 'a', kind: NoteKind.link),
        results(firstPageData, query: 'a', kind: NoteKind.link),
      ],
    );

    blocTest<NotesFeedBloc, NotesFeedState>(
      'null clears the filter',
      build: () {
        stubPage(firstPage);

        return NotesFeedBloc(repository);
      },
      seed: () => results(mergedData, kind: NoteKind.link),
      act: (bloc) => bloc.add(const NotesFeedEvent.kindFilterChanged(null)),
      expect: () => [const NotesFeedState(), results(firstPageData)],
    );

    late Completer<PaginatedListItems<Note>> heldKindPage;

    blocTest<NotesFeedBloc, NotesFeedState>(
      'the same filter again while its page loads still ends in results',
      build: () {
        heldKindPage = Completer<PaginatedListItems<Note>>();
        when(
          () => repository.getNotes(page: 1, query: '', kind: NoteKind.link),
        ).thenAnswer((_) => heldKindPage.future);

        return NotesFeedBloc(repository);
      },
      seed: () => results(firstPageData),
      act: (bloc) async {
        bloc
          ..add(const NotesFeedEvent.kindFilterChanged(NoteKind.link))
          ..add(const NotesFeedEvent.kindFilterChanged(NoteKind.link));
        await pumpEventQueue();
        heldKindPage.complete(firstPage);
        await pumpEventQueue();
      },
      expect: () => [
        const NotesFeedState(kind: NoteKind.link),
        results(firstPageData, kind: NoteKind.link),
      ],
    );

    final pendingQuery = Completer<PaginatedListItems<Note>>();

    blocTest<NotesFeedBloc, NotesFeedState>(
      'drops a query result that lands after the filter changed',
      build: () {
        when(
          () => repository.getNotes(page: 1, query: 'a', kind: null),
        ).thenAnswer((_) => pendingQuery.future);
        stubPage(firstPage, query: 'a', kind: NoteKind.link);

        return NotesFeedBloc(repository);
      },
      act: (bloc) async {
        bloc.add(const NotesFeedEvent.queryChanged('a'));
        await pumpEventQueue();
        bloc.add(const NotesFeedEvent.kindFilterChanged(NoteKind.link));
        await pumpEventQueue();
        pendingQuery.complete(secondPage);
        await pumpEventQueue();
      },
      expect: () => [
        const NotesFeedState(query: 'a'),
        const NotesFeedState(query: 'a', kind: NoteKind.link),
        results(firstPageData, query: 'a', kind: NoteKind.link),
      ],
    );
  });

  group('on a repository change', () {
    blocTest<NotesFeedBloc, NotesFeedState>(
      'refreshes the loaded feed',
      build: () {
        stubPage(secondPage);

        return NotesFeedBloc(repository);
      },
      seed: () => results(firstPageData),
      act: (_) => changes.add(null),
      expect: () => [results(PaginatedData.fromApi(secondPage))],
    );

    blocTest<NotesFeedBloc, NotesFeedState>(
      'is ignored while the first page is loading',
      build: () => NotesFeedBloc(repository),
      act: (_) => changes.add(null),
      expect: () => <NotesFeedState>[],
    );
  });
}
