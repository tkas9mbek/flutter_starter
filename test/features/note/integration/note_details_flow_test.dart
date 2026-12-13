import 'package:flutter_test/flutter_test.dart';
import 'package:starter/features/note/domain/note_repository.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_create_request.dart';
import 'package:starter/features/note/ui/details/bloc/note_details_bloc.dart';
import 'package:starter/features/note/ui/feed/bloc/notes_feed_bloc.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';

import '../data/build_note_repository.dart';
import '../data/throwing_note_data_source.dart';
import '../model/note_mock_models.dart';

void main() {
  Future<NoteDetailsBloc> openDetails(
    NoteRepository repository,
    Note note,
  ) async {
    final bloc = NoteDetailsBloc(repository)
      ..add(NoteDetailsEvent.opened(note));
    addTearDown(bloc.close);
    await bloc.stream.first;

    return bloc;
  }

  Future<NoteDetailsState> settled(NoteDetailsBloc bloc) =>
      bloc.stream.firstWhere((state) => !state.isWorking);

  Note? firstFeedItem(NotesFeedState state) => switch (state.status) {
    ResultsNotesFeedStatus(:final data) => data.items.firstOrNull,
    LoadingNotesFeedStatus() || FailureNotesFeedStatus() => null,
  };

  final openTask = NoteMockModels.task;

  test('completing a task updates a feed on the same repository', () async {
    final repository = buildNoteRepository();
    final feed = NotesFeedBloc(repository)
      ..add(const NotesFeedEvent.requested());
    addTearDown(feed.close);
    await feed.stream.firstWhere(
      (state) => state.status is ResultsNotesFeedStatus,
    );
    final task = await repository.createNote(
      const NoteCreateRequest.task(title: 'Flow task'),
    );
    await feed.stream.firstWhere((state) => firstFeedItem(state) == task);
    final details = await openDetails(repository, task);

    final refreshedFeed = feed.stream.firstWhere(
      (state) =>
          firstFeedItem(state)?.id == task.id && firstFeedItem(state) != task,
    );
    details.add(NoteDetailsEvent.completionChanged(task.id, isDone: true));
    final detailsState = await settled(details);
    final feedState = await refreshedFeed;

    expect(detailsState.status, const NoteDetailsStatus.idle());
    expect((detailsState.note! as TaskNote).isDone, isTrue);
    expect(firstFeedItem(feedState), detailsState.note);
  });

  test('deleting a note takes it off a feed on the same repository', () async {
    final repository = buildNoteRepository();
    final feed = NotesFeedBloc(repository)
      ..add(const NotesFeedEvent.requested());
    addTearDown(feed.close);
    final loaded = await feed.stream.firstWhere(
      (state) => state.status is ResultsNotesFeedStatus,
    );
    final target = firstFeedItem(loaded)!;
    final details = await openDetails(repository, target);

    final refreshedFeed = feed.stream.firstWhere(
      (state) => firstFeedItem(state) != target,
    );
    details.add(NoteDetailsEvent.deleted(target.id));
    final detailsState = await settled(details);
    final feedState = await refreshedFeed;

    expect(detailsState.status, const NoteDetailsStatus.deleted());
    final ids = switch (feedState.status) {
      ResultsNotesFeedStatus(:final data) => data.items.map((note) => note.id),
      LoadingNotesFeedStatus() || FailureNotesFeedStatus() => null,
    };
    expect(ids, isNot(contains(target.id)));
  });

  test('a note the backend no longer has fails with its 404', () async {
    final details = await openDetails(buildNoteRepository(), openTask);

    details.add(
      const NoteDetailsEvent.completionChanged('missing-id', isDone: true),
    );
    final state = await settled(details);

    expect(state.note, openTask);
    expect(
      state.status,
      isA<FailureNoteDetailsStatus>().having(
        (failure) => failure.exception,
        'exception',
        isA<ServerException>().having(
          (exception) => exception.statusCode,
          'statusCode',
          404,
        ),
      ),
    );
  });

  test('a failing data source ends in failure, note unchanged', () async {
    final details = await openDetails(
      buildNoteRepository(dataSource: const ThrowingNoteDataSource()),
      openTask,
    );

    details.add(NoteDetailsEvent.completionChanged(openTask.id, isDone: true));
    final state = await settled(details);

    expect(state.note, openTask);
    expect(
      state.status,
      isA<FailureNoteDetailsStatus>().having(
        (failure) => failure.exception,
        'exception',
        isA<NoInternetException>(),
      ),
    );
  });
}
