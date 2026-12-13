import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:starter/features/note/model/note_attachment_kind.dart';
import 'package:starter/features/note/model/note_issue.dart';
import 'package:starter/features/note/model/picked_attachment.dart';
import 'package:starter/features/note/ui/details/widget/memory_note_details_card.dart';
import 'package:starter/features/note/ui/editor/bloc/note_attachments_bloc.dart';
import 'package:starter/features/note/ui/editor/widget/note_attachment_tile.dart';
import 'package:starter/features/note/ui/editor/widget/note_attachments_section.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/l10n/generated/l10n.dart';
import 'package:starter_uikit/l10n/generated/l10n.dart';
import 'package:starter_uikit/theme/theme_provider.dart';

import '../model/note_mock_models.dart';

class _MockNoteAttachmentsBloc
    extends MockBloc<NoteAttachmentsEvent, NoteAttachmentsState>
    implements NoteAttachmentsBloc {}

void main() {
  late _MockNoteAttachmentsBloc bloc;

  const photo = PickedAttachment(
    path: '/gallery/beach.jpg',
    name: 'beach.jpg',
    kind: NoteAttachmentKind.photo,
    sizeBytes: 2 * 1024 * 1024,
  );
  const kinds = {NoteAttachmentKind.photo, NoteAttachmentKind.video};

  NoteAttachmentUpload upload(NoteAttachmentUploadStatus status) =>
      NoteAttachmentUpload(id: 'upload-1', file: photo, status: status);

  NoteAttachmentsState shown(NoteAttachmentUploadStatus status) =>
      NoteAttachmentsState(
        kinds: kinds,
        pickCount: 1,
        uploads: [upload(status)],
      );

  setUpAll(() => registerFallbackValue(const NoteAttachmentsEvent.removed('')));

  void stub(NoteAttachmentsState state) {
    bloc = _MockNoteAttachmentsBloc();
    whenListen(
      bloc,
      const Stream<NoteAttachmentsState>.empty(),
      initialState: state,
    );
  }

  // ThemeProvider sits above MaterialApp, as in the app, so the add menu's
  // bottom sheet still finds it.
  Widget app(Widget child, {String language = 'en'}) => ThemeProvider(
    child: MaterialApp(
      locale: Locale(language),
      localizationsDelegates: const [
        Localizer.delegate,
        UikitLocalizer.delegate,
        ToolkitLocalizer.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: Localizer.delegate.supportedLocales,
      home: BlocProvider<NoteAttachmentsBloc>.value(
        value: bloc,
        child: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    ),
  );

  group('smoke', () {
    final states = <String, NoteAttachmentsState>{
      'empty': const NoteAttachmentsState(kinds: kinds),
      'uploading 40 %': shown(
        const NoteAttachmentUploadStatus.uploading(progress: 0.4),
      ),
      'done': shown(NoteAttachmentUploadStatus.done(NoteMockModels.attachment)),
      'failed': shown(
        const NoteAttachmentUploadStatus.failed(NoInternetException()),
      ),
      'rejected': shown(
        const NoteAttachmentUploadStatus.rejected(NoteIssue.attachmentTooLarge),
      ),
    };

    for (final language in ['en', 'ru']) {
      states.forEach(
        (name, state) => testWidgets(
          'NoteAttachmentsSection $name builds in $language',
          (tester) async {
            stub(state);

            await tester.pumpWidget(
              app(const NoteAttachmentsSection(), language: language),
            );
            // An uploading row spins forever, so one frame is enough.
            await tester.pump();

            expect(tester.takeException(), isNull);
          },
        ),
      );
    }

    testWidgets('MemoryNoteDetailsCard builds with and without files', (
      tester,
    ) async {
      stub(const NoteAttachmentsState());

      for (final note in [
        NoteMockModels.memory,
        NoteMockModels.memory.copyWith(attachments: const []),
      ]) {
        await tester.pumpWidget(app(MemoryNoteDetailsCard(note: note)));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      }
    });
  });

  testWidgets('an uploading row shows its percent', (tester) async {
    stub(shown(const NoteAttachmentUploadStatus.uploading(progress: 0.4)));
    final localizer = await Localizer.load(const Locale('en'));

    await tester.pumpWidget(app(const NoteAttachmentsSection()));
    await tester.pump();

    expect(find.text(localizer.noteAttachmentUploading(40)), findsOneWidget);
  });

  testWidgets('the add menu lists only the kinds the picker supports', (
    tester,
  ) async {
    stub(const NoteAttachmentsState(kinds: kinds));
    final localizer = await Localizer.load(const Locale('en'));

    await tester.pumpWidget(app(const NoteAttachmentsSection()));
    await tester.pumpAndSettle();
    await tester.tap(find.text(localizer.noteAttachmentAdd));
    await tester.pumpAndSettle();
    await tester.tap(find.text(localizer.noteAttachmentKindVideo));
    await tester.pumpAndSettle();

    expect(find.text(localizer.noteAttachmentKindFile), findsNothing);
    verify(
      () => bloc.add(
        const NoteAttachmentsEvent.pickRequested(NoteAttachmentKind.video),
      ),
    ).called(1);
  });

  testWidgets('a failed row retries on tap and removes from its button', (
    tester,
  ) async {
    stub(const NoteAttachmentsState());
    final localizer = await Localizer.load(const Locale('en'));
    var retries = 0;
    var removals = 0;

    await tester.pumpWidget(
      app(
        NoteAttachmentTile(
          upload: upload(
            const NoteAttachmentUploadStatus.failed(NoInternetException()),
          ),
          onRetry: () => retries++,
          onRemove: () => removals++,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(localizer.noteAttachmentRetry));
    await tester.tap(
      find.bySemanticsLabel(localizer.noteAttachmentRemove(photo.name)),
    );

    expect(retries, 1);
    expect(removals, 1);
  });

  testWidgets('the details card lists each file with its kind and size', (
    tester,
  ) async {
    stub(const NoteAttachmentsState());
    final localizer = await Localizer.load(const Locale('en'));
    final attachment = NoteMockModels.memory.attachments.single;

    await tester.pumpWidget(
      app(MemoryNoteDetailsCard(note: NoteMockModels.memory)),
    );
    await tester.pumpAndSettle();

    expect(find.text(attachment.name), findsOneWidget);
    expect(
      find.text(
        '${localizer.noteAttachmentKindVideo} · '
        '${localizer.noteAttachmentSize('2.3')}',
      ),
      findsOneWidget,
    );
  });
}
