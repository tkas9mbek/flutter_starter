import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:starter/features/note/model/note_attachment_kind.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter/features/note/ui/editor/bloc/link_preview_bloc.dart';
import 'package:starter/features/note/ui/editor/bloc/note_attachments_bloc.dart';
import 'package:starter/features/note/ui/editor/model/note_editor_field.dart';
import 'package:starter/features/note/ui/editor/model/note_editor_form.dart';
import 'package:starter/features/note/ui/editor/model/note_editor_ui_model.dart';
import 'package:starter/features/note/ui/editor/widget/link_preview_card.dart';
import 'package:starter/features/note/ui/editor/widget/note_editor_field_view.dart';
import 'package:starter/features/note/ui/editor/widget/note_editor_fields.dart';
import 'package:starter/features/note/ui/feed/widget/note_create_button.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/l10n/generated/l10n.dart';
import 'package:starter_uikit/l10n/generated/l10n.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/form/app_form.dart';

import '../../../support/pump.dart';
import '../model/note_mock_models.dart';

class _MockLinkPreviewBloc extends MockBloc<LinkPreviewEvent, LinkPreviewState>
    implements LinkPreviewBloc {}

class _MockNoteAttachmentsBloc
    extends MockBloc<NoteAttachmentsEvent, NoteAttachmentsState>
    implements NoteAttachmentsBloc {}

void main() {
  late _MockLinkPreviewBloc previewBloc;
  late _MockNoteAttachmentsBloc attachmentsBloc;

  setUp(() {
    previewBloc = _MockLinkPreviewBloc();
    whenListen(
      previewBloc,
      const Stream<LinkPreviewState>.empty(),
      initialState: const LinkPreviewState.idle(),
    );
    attachmentsBloc = _MockNoteAttachmentsBloc();
    whenListen(
      attachmentsBloc,
      const Stream<NoteAttachmentsState>.empty(),
      initialState: const NoteAttachmentsState(
        kinds: {NoteAttachmentKind.photo},
      ),
    );
  });

  Widget provided(Widget child) => MultiBlocProvider(
    providers: [
      BlocProvider<LinkPreviewBloc>.value(value: previewBloc),
      BlocProvider<NoteAttachmentsBloc>.value(value: attachmentsBloc),
    ],
    child: SingleChildScrollView(child: AppForm(child: child)),
  );

  group('smoke', () {
    final cases = <String, Widget Function()>{
      for (final field in NoteEditorField.values)
        'NoteEditorFieldView $field': () => NoteEditorFieldView(field: field),
      'LinkPreviewCard idle': () =>
          const LinkPreviewCard(state: LinkPreviewState.idle()),
      'LinkPreviewCard loaded': () => LinkPreviewCard(
        state: LinkPreviewState.success(NoteMockModels.linkPreview),
      ),
      'LinkPreviewCard failure': () => const LinkPreviewCard(
        state: LinkPreviewState.failure(NoInternetException()),
      ),
      'NoteCreateButton': () => const NoteCreateButton(),
    };

    for (final language in ['en', 'ru']) {
      cases.forEach(
        (name, build) =>
            testWidgets('$name builds in $language', (tester) async {
              await tester.pumpWidget(
                wrapWidget(provided(build()), language: language),
              );
              await tester.pumpAndSettle();

              expect(tester.takeException(), isNull);
            }),
      );
    }

    // The adaptive spinner never settles, so this case pumps one frame.
    testWidgets('LinkPreviewCard loading builds', (tester) async {
      await tester.pumpWidget(
        wrapWidget(
          provided(const LinkPreviewCard(state: LinkPreviewState.loading())),
          language: 'en',
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });

  group('the fields a kind shows', () {
    Future<Localizer> pumpKind(WidgetTester tester, NoteKind kind) async {
      final localizer = await Localizer.load(const Locale('en'));
      final editor = NoteEditorUiModel.from(kind, localizer);

      await tester.pumpWidget(
        wrapWidget(
          provided(NoteEditorFields(fields: editor.fields)),
          language: 'en',
        ),
      );
      await tester.pumpAndSettle();

      return localizer;
    }

    testWidgets('an event shows an end time and no URL', (tester) async {
      final localizer = await pumpKind(tester, NoteKind.event);

      expect(find.text(localizer.endTime), findsWidgets);
      expect(find.text(localizer.noteUrl), findsNothing);
    });

    testWidgets('a link shows a URL and no end time', (tester) async {
      final localizer = await pumpKind(tester, NoteKind.link);

      expect(find.text(localizer.noteUrl), findsWidgets);
      expect(find.text(localizer.endTime), findsNothing);
    });
  });

  testWidgets(
    'issues on fields:a rejected field shows the issue until it is edited',
    (tester) async {
      final formKey = GlobalKey<AppFormState>();
      final issues = <String, String>{};

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            Localizer.delegate,
            UikitLocalizer.delegate,
            ToolkitLocalizer.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          home: ThemeProvider(
            child: Scaffold(
              body: AppForm(
                key: formKey,
                child: NoteEditorFieldView(
                  field: NoteEditorField.title,
                  issueFor: (name) => issues[name],
                  onEdited: issues.clear,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'Title');
      formKey.currentState!.saveAndValidate();
      await tester.pumpAndSettle();

      expect(find.text('Bad title'), findsNothing);

      issues[NoteEditorForm.titleField] = 'Bad title';
      formKey.currentState!.saveAndValidate();
      await tester.pumpAndSettle();

      expect(find.text('Bad title'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'Better title');
      await tester.pumpAndSettle();

      expect(find.text('Bad title'), findsNothing);
    },
  );

  testWidgets('NoteCreateButton: offers every kind', (tester) async {
    final localizer = await Localizer.load(const Locale('en'));

    await tester.pumpWidget(
      wrapWidget(provided(const NoteCreateButton()), language: 'en'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(NoteCreateButton));
    await tester.pumpAndSettle();

    expect(find.text(localizer.noteKindTask), findsOneWidget);
    expect(find.text(localizer.noteKindLink), findsOneWidget);
    expect(find.text(localizer.noteKindMemory), findsOneWidget);
  });

  testWidgets(
    'LinkPreviewCard: a failed preview retries through the callback',
    (tester) async {
      var retries = 0;

      await tester.pumpWidget(
        wrapWidget(
          provided(
            LinkPreviewCard(
              state: const LinkPreviewState.failure(NoInternetException()),
              onRetry: () => retries++,
            ),
          ),
          language: 'en',
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find
            .descendant(
              of: find.byType(LinkPreviewCard),
              matching: find.byType(GestureDetector),
            )
            .last,
      );

      expect(retries, 1);
    },
  );

  testWidgets('NoteUrlField: asks for a preview when it loses focus', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWidget(
        provided(const NoteEditorFieldView(field: NoteEditorField.url)),
        language: 'en',
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'https://dart.dev');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    verify(
      () =>
          previewBloc.add(const LinkPreviewEvent.requested('https://dart.dev')),
    ).called(1);
  });
}
