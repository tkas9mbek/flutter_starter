import 'package:flutter_test/flutter_test.dart';
import 'package:starter/features/note/data/mock/mock_note_scenarios.dart';
import 'package:starter/features/note/domain/note_repository.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_create_request.dart';
import 'package:starter/features/note/ui/editor/bloc/link_preview_bloc.dart';
import 'package:starter/features/note/ui/editor/bloc/note_editor_bloc.dart';
import 'package:starter/features/note/ui/feed/bloc/notes_feed_bloc.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';

import '../data/build_note_repository.dart';
import '../data/throwing_note_data_source.dart';

void main() {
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
          final repository = buildNoteRepository();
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
        buildNoteRepository(dataSource: const ThrowingNoteDataSource()),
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
      final bloc = LinkPreviewBloc(buildNoteRepository());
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
        isA<SuccessLinkPreviewState>().having(
          (success) => success.preview.host,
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
