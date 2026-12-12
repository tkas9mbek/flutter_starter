import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter/features/note/ui/feed/bloc/notes_feed_bloc.dart';
import 'package:starter/features/note/ui/feed/widget/note_day_header.dart';
import 'package:starter/features/note/ui/feed/widget/note_feed_tile.dart';
import 'package:starter/features/note/ui/feed/widget/note_kind_filter_chips.dart';
import 'package:starter/features/note/ui/feed/widget/notes_feed_list.dart';
import 'package:starter/features/note/ui/feed/widget/notes_feed_loading_skeleton.dart';
import 'package:starter/features/note/ui/feed/widget/notes_feed_status_body.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/data/model/paginated_list_items.dart';
import 'package:starter_toolkit/l10n/generated/l10n.dart';
import 'package:starter_toolkit/utils/bloc/bloc_load_state.dart';
import 'package:starter_toolkit/utils/bloc/paginated_data.dart';
import 'package:starter_uikit/l10n/generated/l10n.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/status/failure_widget.dart';

import '../model/note_mock_models.dart';

class _MockNotesFeedBloc extends MockBloc<NotesFeedEvent, NotesFeedState>
    implements NotesFeedBloc {}

const _exception = NoInternetException();

PaginatedData<Note> _data(List<Note> notes, {int pagesCount = 1}) =>
    PaginatedData.fromApi(
      PaginatedListItems(
        pageLimit: notes.length,
        countItems: notes.length * pagesCount,
        countPages: pagesCount,
        elements: notes,
      ),
    );

void main() {
  late _MockNotesFeedBloc bloc;

  setUp(() {
    bloc = _MockNotesFeedBloc();
    whenListen(
      bloc,
      const Stream<NotesFeedState>.empty(),
      initialState: const NotesFeedState(),
    );
  });

  Widget app(Widget child, {String language = 'en', double textScale = 1}) =>
      MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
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
          home: ThemeProvider(
            child: BlocProvider<NotesFeedBloc>.value(
              value: bloc,
              child: Scaffold(body: child),
            ),
          ),
        ),
      );

  NotesFeedState results(
    PaginatedData<Note> data, {
    BlocLoadState loadMoreState = BlocLoadState.loaded,
    AppException? loadMoreException,
    String query = '',
  }) => NotesFeedState(
    query: query,
    status: NotesFeedStatus.results(
      data: data,
      loadMoreState: loadMoreState,
      loadMoreException: loadMoreException,
    ),
  );

  group('smoke', () {
    final now = DateTime(2025, 1, 25);
    final cases = <String, Widget Function()>{
      for (final note in NoteMockModels.all)
        'NoteFeedTile ${note.runtimeType}': () =>
            NoteFeedTile(note: note, now: now),
      'NoteDayHeader': () => NoteDayHeader(day: DateTime(2025, 1, 10)),
      'NoteKindFilterChips': () =>
          NoteKindFilterChips(selected: NoteKind.link, onSelected: (_) {}),
      'NotesFeedStatusBody failure': () => const NotesFeedStatusBody(
        state: NotesFeedState(status: NotesFeedStatus.failure(_exception)),
      ),
      'NotesFeedStatusBody empty': () =>
          NotesFeedStatusBody(state: results(_data(const []))),
      'NotesFeedStatusBody empty search': () =>
          NotesFeedStatusBody(state: results(_data(const []), query: 'x')),
      'NotesFeedStatusBody results': () =>
          NotesFeedStatusBody(state: results(_data(NoteMockModels.all))),
      'NotesFeedStatusBody load-more failure': () => NotesFeedStatusBody(
        state: results(
          _data(NoteMockModels.all, pagesCount: 2),
          loadMoreState: BlocLoadState.failure,
          loadMoreException: _exception,
        ),
      ),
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

    // The shimmer never settles, so this case pumps one frame.
    testWidgets('NotesFeedStatusBody loading shows the skeleton', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(const NotesFeedStatusBody(state: NotesFeedState())),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.byType(NotesFeedLoadingSkeleton), findsOneWidget);
    });
  });

  group('NotesFeedList', () {
    testWidgets('shows a day header only where the day changes', (
      tester,
    ) async {
      final sameDay = NoteMockModels.task.copyWith(id: 'same-day');

      await tester.pumpWidget(
        app(
          NotesFeedList(
            data: _data([NoteMockModels.task, sameDay, NoteMockModels.event]),
            loadMoreState: BlocLoadState.loaded,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NoteFeedTile), findsNWidgets(3));
      expect(find.byType(NoteDayHeader), findsNWidgets(2));
    });

    testWidgets('a failed page shows a retry that requests it again', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          NotesFeedList(
            data: _data([NoteMockModels.task], pagesCount: 2),
            loadMoreState: BlocLoadState.failure,
            loadMoreException: _exception,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byWidgetPredicate((widget) => widget is FailureWidget),
          matching: find.byType(GestureDetector),
        ),
      );

      verify(
        () => bloc.add(const NotesFeedEvent.loadMoreRequested()),
      ).called(1);
    });
  });

  group('NoteKindFilterChips', () {
    for (final (label, kind) in [('Link', NoteKind.link), ('All', null)]) {
      testWidgets('reports $kind when "$label" is tapped', (tester) async {
        NoteKind? selected = NoteKind.task;

        await tester.pumpWidget(
          app(
            NoteKindFilterChips(
              selected: NoteKind.task,
              onSelected: (kind) => selected = kind,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));

        expect(selected, kind);
      });
    }
  });

  group('large accessibility text', () {
    for (final note in NoteMockModels.all) {
      testWidgets('the ${note.runtimeType} tile does not overflow', (
        tester,
      ) async {
        await tester.pumpWidget(
          app(
            SingleChildScrollView(
              child: NoteFeedTile(note: note, now: DateTime(2025, 1, 25)),
            ),
            textScale: 3,
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text(note.title), findsOneWidget);
      });
    }
  });
}
