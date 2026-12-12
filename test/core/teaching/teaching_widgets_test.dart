import 'package:auto_route/auto_route.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter/core/global/global_variables.dart';
import 'package:starter/core/router/app_router.dart';
import 'package:starter/core/teaching/model/teaching.dart';
import 'package:starter/core/teaching/model/teaching_catalog.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/model/teaching_topic.dart';
import 'package:starter/core/teaching/ui/patterns/screen/patterns_screen.dart';
import 'package:starter/core/teaching/ui/patterns/widget/pattern_tile.dart';
import 'package:starter/core/teaching/ui/sheet/widget/teaching_button.dart';
import 'package:starter/core/teaching/ui/sheet/widget/teaching_sheet.dart';
import 'package:starter/features/application/environment/model/app_environment.dart';
import 'package:starter/features/application/global/bloc/auth_bloc.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';

import '../../support/pump.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

const _liveLink = 'Open live example';

Teaching _teaching({PageRouteInfo<Object?>? route}) => Teaching(
  id: 'test',
  pattern: 'Test pattern',
  summary: 'A summary.',
  topic: TeachingTopic.branching,
  ruleIds: const ['POLY-2', 'POLY-7'],
  sources: const ['lib/core/di/app_module.dart'],
  screens: const {TeachingScreen.patterns},
  route: route,
);

void main() {
  late _MockAuthBloc authBloc;

  void signIn({required bool signedIn}) => whenListen(
    authBloc,
    const Stream<AuthState>.empty(),
    initialState: signedIn
        ? const AuthState.authenticated()
        : const AuthState.unauthenticated(),
  );

  Future<void> useEnvironment(AppEnvironment environment) async {
    if (getIt.isRegistered<AppEnvironment>()) {
      await getIt.unregister<AppEnvironment>();
    }

    getIt.registerSingleton<AppEnvironment>(environment);
  }

  setUp(() async {
    authBloc = _MockAuthBloc();
    signIn(signedIn: true);
    await useEnvironment(AppEnvironment.mock());
  });

  tearDown(() => getIt.unregister<AppEnvironment>());

  // The sheet is a modal route, so the theme and the auth bloc sit above the app, as in `Application`.
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpTall(
    ThemeProvider(
      child: BlocProvider<AuthBloc>.value(
        value: authBloc,
        child: wrapWidget(child),
      ),
    ),
  );

  Iterable<AppListTile> liveLinks(WidgetTester tester) => tester
      .widgetList<AppListTile>(find.widgetWithText(AppListTile, _liveLink));

  group('smoke', () {
    final cases = <String, Widget Function()>{
      'PatternsScreen': () => const PatternsScreen(),
      for (final screen in TeachingScreen.values)
        'TeachingSheet $screen': () =>
            TeachingSheet(teachings: TeachingCatalog.forScreen(screen)),
      for (final teaching in TeachingCatalog.all)
        'PatternTile ${teaching.id}': () => PatternTile(teaching: teaching),
    };

    cases.forEach(
      (name, build) => testWidgets('$name builds', (tester) async {
        await pump(tester, build());

        expect(tester.takeException(), isNull);
      }),
    );
  });

  group('TeachingButton', () {
    testWidgets('renders nothing when the banner is off', (tester) async {
      await useEnvironment(AppEnvironment.prod());

      await pump(tester, const TeachingButton(screen: TeachingScreen.patterns));

      expect(find.byType(IconButton), findsNothing);
    });

    testWidgets('opens a sheet with the pattern name and rule IDs', (
      tester,
    ) async {
      final teaching = TeachingCatalog.forScreen(TeachingScreen.patterns).first;

      await pump(tester, const TeachingButton(screen: TeachingScreen.patterns));
      await tester.tap(find.byType(IconButton));
      await tester.pumpAndSettle();

      expect(find.byType(TeachingSheet), findsOneWidget);
      expect(find.text(teaching.pattern), findsOneWidget);
      for (final ruleId in teaching.ruleIds) {
        expect(find.textContaining(ruleId), findsWidgets);
      }
    });
  });

  testWidgets('PatternTile opens the sheet for its teaching', (tester) async {
    await pump(tester, PatternTile(teaching: TeachingCatalog.all.first));
    await tester.tap(find.byType(PatternTile));
    await tester.pumpAndSettle();

    expect(find.byType(TeachingSheet), findsOneWidget);
  });

  group('Open live example', () {
    testWidgets('is absent for a teaching without a route', (tester) async {
      await pump(tester, TeachingSheet(teachings: [_teaching()]));

      expect(liveLinks(tester), isEmpty);
    });

    testWidgets('is disabled while signed out', (tester) async {
      signIn(signedIn: false);

      await pump(
        tester,
        TeachingSheet(teachings: [_teaching(route: const CalendarRoute())]),
      );

      expect(liveLinks(tester), isNotEmpty);
      expect(liveLinks(tester).where((tile) => tile.onTap != null), isEmpty);
    });

    testWidgets('is enabled for a route while signed in', (tester) async {
      await pump(
        tester,
        TeachingSheet(teachings: [_teaching(route: const CalendarRoute())]),
      );

      expect(liveLinks(tester).single.onTap, isNotNull);
    });
  });
}
