import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_action.dart';
import 'package:starter/features/note/ui/details/bloc/note_details_bloc.dart';
import 'package:starter/features/note/ui/details/widget/checklist_items_card.dart';
import 'package:starter/features/note/ui/details/widget/note_actions_bar.dart';
import 'package:starter/features/note/ui/details/widget/note_details_body.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_toolkit/l10n/generated/l10n.dart';
import 'package:starter_uikit/l10n/generated/l10n.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';

import '../model/note_mock_models.dart';

class _MockNoteDetailsBloc extends MockBloc<NoteDetailsEvent, NoteDetailsState>
    implements NoteDetailsBloc {}

void main() {
  late _MockNoteDetailsBloc bloc;

  setUpAll(() => registerFallbackValue(const NoteDetailsEvent.deleted('')));

  setUp(() {
    bloc = _MockNoteDetailsBloc();
    whenListen(
      bloc,
      const Stream<NoteDetailsState>.empty(),
      initialState: const NoteDetailsState(),
    );
  });

  Widget app(Widget child, {String language = 'en'}) => MaterialApp(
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
    home: ThemeProvider(
      child: BlocProvider<NoteDetailsBloc>.value(
        value: bloc,
        child: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    ),
  );

  NoteDetailsState shown(Note note, [NoteDetailsStatus? status]) =>
      NoteDetailsState(
        note: note,
        status: status ?? const NoteDetailsStatus.idle(),
      );

  final doneTask = NoteMockModels.task.copyWith(isDone: true);

  group('smoke', () {
    final cases = <String, Widget Function()>{
      for (final note in NoteMockModels.all)
        'NoteDetailsBody ${note.runtimeType}': () => SizedBox(
          height: 1200,
          child: NoteDetailsBody(note: note, state: shown(note)),
        ),
      'NoteActionsBar open task': () => NoteActionsBar(
        note: NoteMockModels.task,
        state: shown(NoteMockModels.task),
      ),
      'NoteActionsBar done task': () =>
          NoteActionsBar(note: doneTask, state: shown(doneTask)),
      'NoteActionsBar link': () => NoteActionsBar(
        note: NoteMockModels.link,
        state: shown(NoteMockModels.link),
      ),
      'NoteActionsBar unknown': () => NoteActionsBar(
        note: NoteMockModels.unknown,
        state: shown(NoteMockModels.unknown),
      ),
      'ChecklistItemsCard': () =>
          ChecklistItemsCard(note: NoteMockModels.checklist, enabled: true),
      'ChecklistItemsCard disabled': () =>
          ChecklistItemsCard(note: NoteMockModels.checklist, enabled: false),
    };

    for (final language in ['en', 'ru']) {
      cases.forEach(
        (name, build) =>
            testWidgets('$name builds in $language', (tester) async {
              await tester.pumpWidget(app(build(), language: language));
              await tester.pumpAndSettle();

              expect(tester.takeException(), isNull);
            }),
      );
    }
  });

  group('NoteActionsBar', () {
    final cases = <String, (Note, List<String>)>{
      'open task': (NoteMockModels.task, ['Mark as done', 'Delete note']),
      'done task': (doneTask, ['Mark as not done', 'Delete note']),
      'link': (NoteMockModels.link, ['Refresh preview', 'Delete note']),
      'unknown': (NoteMockModels.unknown, []),
    };

    cases.forEach(
      (name, testCase) =>
          testWidgets('shows the actions of $name', (tester) async {
            final (note, labels) = testCase;

            await tester.pumpWidget(
              app(NoteActionsBar(note: note, state: shown(note))),
            );
            await tester.pumpAndSettle();

            expect(
              tester
                  .widgetList<AppListTile>(find.byType(AppListTile))
                  .map((tile) => tile.title),
              labels,
            );
          }),
    );

    testWidgets('a tap sends the action event', (tester) async {
      final task = NoteMockModels.task;

      await tester.pumpWidget(
        app(NoteActionsBar(note: task, state: shown(task))),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mark as done'));

      verify(
        () =>
            bloc.add(NoteDetailsEvent.completionChanged(task.id, isDone: true)),
      ).called(1);
    });

    testWidgets('delete asks first and sends nothing on cancel', (
      tester,
    ) async {
      final task = NoteMockModels.task;

      await tester.pumpWidget(
        app(NoteActionsBar(note: task, state: shown(task))),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete note'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      verifyNever(() => bloc.add(any()));
    });

    testWidgets('delete sends the event once confirmed', (tester) async {
      final task = NoteMockModels.task;

      await tester.pumpWidget(
        app(NoteActionsBar(note: task, state: shown(task))),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete note'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      verify(() => bloc.add(NoteDetailsEvent.deleted(task.id))).called(1);
    });

    testWidgets('rows ignore taps while an action runs', (tester) async {
      final task = NoteMockModels.task;

      await tester.pumpWidget(
        app(
          NoteActionsBar(
            note: task,
            state: shown(
              task,
              const NoteDetailsStatus.working(action: NoteAction.complete),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(
        tester
            .widgetList<AppListTile>(find.byType(AppListTile))
            .map((tile) => tile.onTap),
        everyElement(isNull),
      );
    });
  });

  testWidgets('ChecklistItemsCard toggles the tapped item', (tester) async {
    final checklist = NoteMockModels.checklist;

    await tester.pumpWidget(
      app(ChecklistItemsCard(note: checklist, enabled: true)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eggs'));

    expect(find.text('2 of 4'), findsOneWidget);
    verify(
      () => bloc.add(
        NoteDetailsEvent.checklistItemToggled(checklist.id, 'i3', isDone: true),
      ),
    ).called(1);
  });
}
