import 'package:flutter_test/flutter_test.dart';
import 'package:starter/features/note/data/mock/mock_note_scenarios.dart';
import 'package:starter/features/note/domain/note_repository.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_create_request.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter/features/note/ui/feed/bloc/notes_feed_bloc.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/utils/bloc/bloc_load_state.dart';

import '../data/build_note_repository.dart';
import '../data/throwing_note_data_source.dart';

void main() {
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
      final bloc = buildFeed(buildNoteRepository());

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
      final bloc = buildFeed(
        buildNoteRepository(dataSource: const ThrowingNoteDataSource()),
      );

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
      final bloc = buildFeed(buildNoteRepository());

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
      final bloc = buildFeed(buildNoteRepository());

      bloc.add(const NotesFeedEvent.kindFilterChanged(NoteKind.checklist));
      final state = (await settled(bloc)).status as ResultsNotesFeedStatus;

      expect(state.data.items, isNotEmpty);
      expect(state.data.items, everyElement(isA<ChecklistNote>()));
    });

    test('a query keeps only the matching notes, case-insensitively', () async {
      final bloc = buildFeed(buildNoteRepository());

      bloc.add(const NotesFeedEvent.queryChanged('PASSPORT'));
      final state = (await settled(bloc)).status as ResultsNotesFeedStatus;

      expect(state.data.items.map((note) => note.title), [
        contains('passport'),
      ]);
    });

    test('a note created elsewhere shows up first after a refresh', () async {
      final repository = buildNoteRepository();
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
}
