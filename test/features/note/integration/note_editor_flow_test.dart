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
import 'package:starter/features/note/ui/editor/bloc/link_preview_bloc.dart';
import 'package:starter/features/note/ui/editor/bloc/note_editor_bloc.dart';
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

  NoteEditorBloc buildEditor(NoteRepository repository) {
    final bloc = NoteEditorBloc(repository);
    addTearDown(bloc.close);

    return bloc;
  }

  Future<NoteEditorState> settled(NoteEditorBloc bloc) =>
      bloc.stream.firstWhere((state) => state is! LoadingNoteEditorState);

  Future<NotesFeedState> feedSettled(NotesFeedBloc bloc) => bloc.stream
      .firstWhere((state) => state.status is! LoadingNotesFeedStatus);

  group('editor flow', () {
    final requests = <NoteCreateRequest, TypeMatcher<Note>>{
      const NoteCreateRequest.task(title: 'Editor task'): isA<TaskNote>(),
      NoteCreateRequest.event(
        title: 'Editor event',
        startsAt: DateTime(2030, 5, 10, 9),
        endsAt: DateTime(2030, 5, 10, 10),
      ): isA<EventNote>(),
      const NoteCreateRequest.checklist(
        title: 'Editor checklist',
        items: ['Milk', 'Bread'],
      ): isA<ChecklistNote>(),
      const NoteCreateRequest.link(
        title: 'Editor link',
        url: 'https://dart.dev',
      ): isA<LinkNote>(),
    };

    requests.forEach(
      (request, variant) => test(
        '${request.title} is saved and the feed shows it first',
        () async {
          final repository = buildRepository();
          final feed = NotesFeedBloc(repository);
          addTearDown(feed.close);
          feed.add(const NotesFeedEvent.requested());
          await feedSettled(feed);
          final editor = buildEditor(repository);

          final feedRefreshed = feedSettled(feed);
          editor.add(NoteEditorEvent.submitted(request));
          final saved = await settled(editor);
          final feedState = await feedRefreshed;

          expect(saved, isA<SuccessNoteEditorState>());
          final note = (saved as SuccessNoteEditorState).note;
          expect(
            note,
            variant.having((note) => note.title, 'title', request.title),
          );
          expect(
            (feedState.status as ResultsNotesFeedStatus).data.items.first,
            note,
          );
        },
      ),
    );

    test('a failing data source ends in failure with the exception', () async {
      final editor = buildEditor(
        buildRepository(const _ThrowingNoteDataSource()),
      );

      editor.add(
        const NoteEditorEvent.submitted(NoteCreateRequest.task(title: 'Lost')),
      );
      final state = await settled(editor);

      expect(
        state,
        isA<FailureNoteEditorState>().having(
          (failure) => failure.exception,
          'exception',
          isA<NoInternetException>(),
        ),
      );
    });
  });

  group('link preview flow', () {
    Future<LinkPreviewState> previewFor(String url) {
      final bloc = LinkPreviewBloc(buildRepository());
      addTearDown(bloc.close);
      bloc.add(LinkPreviewEvent.requested(url));

      return bloc.stream.firstWhere(
        (state) => state is! LoadingLinkPreviewState,
      );
    }

    test('a reachable link loads a preview with its host', () async {
      final state = await previewFor('https://www.example.com/a');

      expect(
        state,
        isA<LoadedLinkPreviewState>().having(
          (loaded) => loaded.preview.host,
          'host',
          'example.com',
        ),
      );
    });

    test('the unreachable sentinel fails with the backend 422', () async {
      final state = await previewFor(MockNoteScenarios.unreachableUrl);

      expect(
        state,
        isA<FailureLinkPreviewState>().having(
          (failure) => failure.exception,
          'exception',
          isA<ServerException>().having(
            (exception) => exception.statusCode,
            'statusCode',
            422,
          ),
        ),
      );
    });
  });
}
