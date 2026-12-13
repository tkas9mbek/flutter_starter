import 'package:flutter_test/flutter_test.dart';
import 'package:starter/features/note/data/mock/mock_attachment_picker_data_source.dart';
import 'package:starter/features/note/data/mock/mock_note_data_source.dart';
import 'package:starter/features/note/domain/note_data_source.dart';
import 'package:starter/features/note/domain/note_repository.dart';
import 'package:starter/features/note/model/link_preview.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_attachment.dart';
import 'package:starter/features/note/model/note_create_request.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter/features/note/model/picked_attachment.dart';
import 'package:starter/features/note/ui/details/bloc/note_details_bloc.dart';
import 'package:starter/features/note/ui/feed/bloc/notes_feed_bloc.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/data/mock/mock_network_behavior.dart';
import 'package:starter_toolkit/data/model/paginated_list_items.dart';
import 'package:starter_toolkit/data/repository_cache/in_memory_repository_cache.dart';
import 'package:starter_toolkit/data/repository_executor/raw_repository_executor.dart';
import 'package:starter_toolkit/data/repository_executor/repository_executor_extensions.dart';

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

  final openTask = Note.task(
    id: 'not-stored',
    title: 'Water the plants',
    createdAt: DateTime(2025, 1, 10),
  );

  test('completing a task updates a feed on the same repository', () async {
    final repository = buildRepository();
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

  test('a failing data source ends in failure, note unchanged', () async {
    final details = await openDetails(
      buildRepository(const _ThrowingNoteDataSource()),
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
