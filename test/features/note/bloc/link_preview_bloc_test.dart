import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:starter/features/note/domain/note_repository.dart';
import 'package:starter/features/note/model/link_preview.dart';
import 'package:starter/features/note/ui/editor/bloc/link_preview_bloc.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';

import '../model/note_mock_models.dart';

class _MockNoteRepository extends Mock implements NoteRepository {}

void main() {
  late _MockNoteRepository repository;

  const url = 'https://www.example.com/article';

  setUp(() => repository = _MockNoteRepository());

  test(
    'initial state is idle()',
    () => expect(
      LinkPreviewBloc(repository).state,
      const LinkPreviewState.idle(),
    ),
  );

  group('on requested() event', () {
    blocTest<LinkPreviewBloc, LinkPreviewState>(
      'a valid URL emits [loading, success]',
      build: () {
        when(
          () => repository.getLinkPreview(url),
        ).thenAnswer((_) async => NoteMockModels.linkPreview);

        return LinkPreviewBloc(repository);
      },
      act: (bloc) => bloc.add(const LinkPreviewEvent.requested(' $url ')),
      expect: () => [
        const LinkPreviewState.loading(),
        LinkPreviewState.success(NoteMockModels.linkPreview),
      ],
    );

    for (final invalid in ['', 'not a url', 'ftp://example.com', 'https://']) {
      blocTest<LinkPreviewBloc, LinkPreviewState>(
        '"$invalid" stays idle and asks for nothing',
        build: () => LinkPreviewBloc(repository),
        act: (bloc) => bloc.add(LinkPreviewEvent.requested(invalid)),
        expect: () => const <LinkPreviewState>[],
        verify: (_) => verifyNever(() => repository.getLinkPreview(any())),
      );
    }

    blocTest<LinkPreviewBloc, LinkPreviewState>(
      'an invalid URL after a preview clears it',
      build: () => LinkPreviewBloc(repository),
      seed: () => LinkPreviewState.success(NoteMockModels.linkPreview),
      act: (bloc) => bloc.add(const LinkPreviewEvent.requested('oops')),
      expect: () => [const LinkPreviewState.idle()],
    );

    blocTest<LinkPreviewBloc, LinkPreviewState>(
      'emits [loading, failure] when the repository throws',
      build: () {
        when(
          () => repository.getLinkPreview(url),
        ).thenThrow(const NoInternetException());

        return LinkPreviewBloc(repository);
      },
      act: (bloc) => bloc.add(const LinkPreviewEvent.requested(url)),
      expect: () => [
        const LinkPreviewState.loading(),
        isA<FailureLinkPreviewState>().having(
          (state) => state.exception,
          'exception',
          isA<NoInternetException>(),
        ),
      ],
    );

    const otherUrl = 'https://dart.dev';
    final otherPreview = NoteMockModels.linkPreview.copyWith(
      title: 'Dart',
      host: 'dart.dev',
    );
    late Completer<LinkPreview> heldFirst;

    blocTest<LinkPreviewBloc, LinkPreviewState>(
      'two quick requests emit only the last preview',
      build: () {
        heldFirst = Completer<LinkPreview>();
        when(
          () => repository.getLinkPreview(url),
        ).thenAnswer((_) => heldFirst.future);
        when(
          () => repository.getLinkPreview(otherUrl),
        ).thenAnswer((_) async => otherPreview);

        return LinkPreviewBloc(repository);
      },
      act: (bloc) async {
        bloc.add(const LinkPreviewEvent.requested(url));
        await pumpEventQueue();
        bloc.add(const LinkPreviewEvent.requested(otherUrl));
        await pumpEventQueue();
        heldFirst.complete(NoteMockModels.linkPreview);
      },
      expect: () => [
        const LinkPreviewState.loading(),
        LinkPreviewState.success(otherPreview),
      ],
    );
  });
}
