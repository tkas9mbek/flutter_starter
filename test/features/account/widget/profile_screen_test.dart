import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:starter/core/environment/model/app_environment.dart';
import 'package:starter/core/global/core_consts.dart';
import 'package:starter/core/global/global_variables.dart';
import 'package:starter/core/preferences/model/language_option.dart';
import 'package:starter/core/preferences/model/theme_mode_option.dart';
import 'package:starter/features/account/ui/profile/bloc/user_bloc.dart';
import 'package:starter/features/account/ui/profile/screen/profile_screen.dart';
import 'package:starter/features/auth/ui/session/bloc/auth_bloc.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_uikit/l10n/generated/l10n.dart';
import 'package:starter_uikit/widgets/dialogs/dropdown_bottom_sheet.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';
import 'package:starter_uikit/widgets/misc/grouped_rows_card.dart';

import '../../../support/environment.dart';
import '../model/profile_mock_models.dart';
import '../support/profile_screen_harness.dart';

void main() {
  setUp(() => useEnvironment(AppEnvironment.prod()));

  tearDown(() => getIt.unregister<AppEnvironment>());

  Future<(ProfileScreenHarness, Localizer)> pumpProfile(
    WidgetTester tester, {
    UserState? userState,
  }) async {
    final harness = ProfileScreenHarness(
      userState ?? UserState.success(ProfileMockModels.user),
    );
    await harness.pump(tester);

    return (harness, Localizer.of(tester.element(find.byType(ProfileScreen))));
  }

  Finder tile(String title) => find.widgetWithText(AppListTile, title);

  testWidgets('a loaded user shows the header and the personal info block', (
    tester,
  ) async {
    final (_, localizer) = await pumpProfile(tester);

    expect(tester.takeException(), isNull);
    expect(find.text(ProfileMockModels.user.name), findsOneWidget);
    expect(find.text(localizer.personalInfo), findsOneWidget);
    expect(tile(localizer.birthday), findsOneWidget);
    expect(tile(localizer.age), findsOneWidget);
  });

  testWidgets('rows show the current theme, language and version', (
    tester,
  ) async {
    final (_, localizer) = await pumpProfile(tester);

    expect(tile(localizer.light), findsOneWidget);
    expect(tile('English'), findsOneWidget);
    expect(tile(CoreConsts.appVersion), findsOneWidget);
  });

  testWidgets('theme and language share one card under Preferences', (
    tester,
  ) async {
    final (_, localizer) = await pumpProfile(tester);
    final themeCard = find.ancestor(
      of: tile(localizer.theme),
      matching: find.byType(GroupedRowsCard),
    );

    expect(
      find.descendant(of: themeCard, matching: tile(localizer.language)),
      findsOneWidget,
    );
    expect(find.text(localizer.preferences), findsOneWidget);
  });

  testWidgets('each block sits under its label and logout comes last', (
    tester,
  ) async {
    final (_, localizer) = await pumpProfile(tester);
    final ordered = [
      find.text(localizer.personalInfo),
      tile(localizer.birthday),
      find.text(localizer.preferences),
      tile(localizer.theme),
      find.text(localizer.about),
      tile(localizer.version),
      tile(localizer.toLogout),
    ];
    final tops = ordered.map((finder) => tester.getTopLeft(finder).dy).toList();

    expect(tops, orderedEquals([...tops]..sort()));
    expect(
      tester.widgetList<AppListTile>(find.byType(AppListTile)).last.title,
      localizer.toLogout,
    );
  });

  for (final (name, userState) in [
    ('loading', const UserState.loading()),
    ('failed', const UserState.failure(NoInternetException())),
  ]) {
    group('while the user is $name', () {
      testWidgets('settings and logout stay reachable', (tester) async {
        final (_, localizer) = await pumpProfile(tester, userState: userState);

        expect(tester.takeException(), isNull);
        expect(find.text(ProfileMockModels.user.name), findsNothing);
        expect(find.text(localizer.personalInfo), findsNothing);
        for (final title in [
          localizer.theme,
          localizer.language,
          localizer.version,
          localizer.toLogout,
        ]) {
          expect(tile(title), findsOneWidget, reason: title);
        }
      });

      testWidgets('tapping logout asks the auth bloc to log out', (
        tester,
      ) async {
        final (harness, localizer) = await pumpProfile(
          tester,
          userState: userState,
        );

        await tester.tap(tile(localizer.toLogout));

        verify(
          () => harness.authBloc.add(const AuthEvent.logoutRequested()),
        ).called(1);
      });
    });
  }

  testWidgets('a failed load retries the user request', (tester) async {
    final (harness, _) = await pumpProfile(
      tester,
      userState: const UserState.failure(NoInternetException()),
    );
    final retry = UikitLocalizer.of(
      tester.element(find.byType(ProfileScreen)),
    ).retry;

    await tester.tap(find.text(retry));

    verify(() => harness.userBloc.add(const UserEvent.requested())).called(1);
  });

  testWidgets('tapping the theme row opens the theme picker', (tester) async {
    final (_, localizer) = await pumpProfile(tester);

    await tester.tap(tile(localizer.theme));
    await tester.pumpAndSettle();

    expect(find.byType(DropdownBottomSheet<ThemeModeOption>), findsOneWidget);
  });

  testWidgets('tapping the language row opens the language picker', (
    tester,
  ) async {
    final (_, localizer) = await pumpProfile(tester);

    await tester.tap(tile(localizer.language));
    await tester.pumpAndSettle();

    expect(find.byType(DropdownBottomSheet<LanguageOption>), findsOneWidget);
  });

  for (final (environment, matcher) in [
    (AppEnvironment.prod(), findsNothing),
    (AppEnvironment.mock(), findsOneWidget),
  ]) {
    testWidgets('the Patterns row in ${environment.name}', (tester) async {
      await useEnvironment(environment);
      await pumpProfile(tester);

      expect(tile('Patterns'), matcher);
    });

    testWidgets('the Why button in ${environment.name}', (tester) async {
      await useEnvironment(environment);
      await pumpProfile(tester);

      expect(find.byTooltip('Why is this built this way?'), matcher);
    });
  }
}
