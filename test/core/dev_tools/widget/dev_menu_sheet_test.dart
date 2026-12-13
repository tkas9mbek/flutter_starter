import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:request_logger/controller/request_logger.dart';
import 'package:request_logger/overlay/request_logger_draggable_pill.dart';
import 'package:request_logger/screen/request_log_list_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:starter/core/dev_tools/ui/dev_menu/widget/dev_menu_sheet.dart';
import 'package:starter/core/environment/model/app_environment.dart';
import 'package:starter/core/global/storage_keys.dart';
import 'package:starter/core/preferences/model/theme_mode_option.dart';
import 'package:starter/core/preferences/ui/language/bloc/language_cubit.dart';
import 'package:starter/core/preferences/ui/theme/bloc/theme_cubit.dart';
import 'package:starter/core/router/app_router.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/dialogs/dropdown_bottom_sheet.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';

import '../../../support/pump.dart';
import '../support/dev_menu_providers.dart';

class _MockStackRouter extends Mock implements StackRouter {}

void main() {
  late SharedPreferences preferences;
  late _MockStackRouter router;

  setUpAll(() => registerFallbackValue(const PatternsRoute()));

  setUp(() async {
    router = _MockStackRouter();
    when(() => router.push<Object?>(any())).thenAnswer((_) async => null);

    SharedPreferences.setMockInitialValues({
      SharedPreferencesKeys.themeMode: 'light',
      SharedPreferencesKeys.languageCode: 'en',
    });
    preferences = await SharedPreferences.getInstance();
  });

  tearDown(RequestLogger.instance.overlay.dismiss);

  // Rows push routes, so the router, the theme and the cubits must sit above the app.
  Future<BuildContext> pumpSheet(
    WidgetTester tester, {
    AppEnvironment? environment,
  }) async {
    await tester.pumpTall(
      StackRouterScope(
        controller: router,
        stateHash: 0,
        child: ThemeProvider(
          child: provideDevMenuCubits(
            preferences: preferences,
            environment: environment,
            child: wrapApp(const DevMenuSheet()),
          ),
        ),
      ),
    );

    return tester.element(find.byType(DevMenuSheet));
  }

  Finder row(String title) => find.widgetWithText(AppListTile, title);

  testWidgets('environment row opens the environment picker', (tester) async {
    await pumpSheet(tester);

    await tester.tap(row(AppEnvironment.mock().name));
    await tester.pumpAndSettle();

    expect(find.byType(DropdownBottomSheet<AppEnvironment>), findsOneWidget);
  });

  testWidgets('theme row switches the theme', (tester) async {
    final context = await pumpSheet(tester);

    await tester.tap(row('Dark'));
    await tester.pump();

    expect(context.read<ThemeCubit>().state, ThemeModeOption.dark);
  });

  testWidgets('language row switches the language', (tester) async {
    final context = await pumpSheet(tester);

    await tester.tap(row('Русский'));
    await tester.pump();

    expect(context.read<LanguageCubit>().state.code, 'ru');
  });

  testWidgets('request log row opens the request log', (tester) async {
    await pumpSheet(tester);

    await tester.tap(row('Request log'));
    await tester.pumpAndSettle();

    expect(find.byType(RequestLogListScreen), findsOneWidget);
    // Opened through the shared navigation, so the banner pill can close it.
    expect(RequestLogger.instance.navigation.isOpen.value, isTrue);
  });

  testWidgets('request log row is hidden when the banner is off', (
    tester,
  ) async {
    await pumpSheet(tester, environment: AppEnvironment.prod());

    expect(row('Request log'), findsNothing);
    expect(row('UI Kit Examples'), findsOneWidget);
  });

  testWidgets('patterns row pushes the Patterns screen', (tester) async {
    await pumpSheet(tester);

    await tester.tap(row('Patterns'));
    await tester.pump();

    verify(() => router.push<Object?>(const PatternsRoute())).called(1);
  });

  testWidgets('patterns row is hidden when the banner is off', (tester) async {
    await pumpSheet(tester, environment: AppEnvironment.prod());

    expect(row('Patterns'), findsNothing);
  });

  // The dev menu opens only before sign-in, so the route must not need AuthenticatedRouter.
  test('PatternsRoute is registered at the root', () {
    final rootRoutes = AppRouter().routes.map((route) => route.name);

    expect(rootRoutes, contains(PatternsRoute.name));
  });

  testWidgets('floating log pill switch shows then hides the pill', (
    tester,
  ) async {
    await pumpSheet(tester);
    final pillSwitch = find.descendant(
      of: row('Floating log pill'),
      matching: find.byType(Switch),
    );

    await tester.tap(pillSwitch);
    await tester.pump();

    expect(find.byType(RequestLoggerDraggablePill), findsOneWidget);
    expect(tester.widget<Switch>(pillSwitch).value, isTrue);

    await tester.tap(pillSwitch);
    await tester.pump();

    expect(find.byType(RequestLoggerDraggablePill), findsNothing);
    expect(tester.widget<Switch>(pillSwitch).value, isFalse);
  });

  testWidgets('floating log pill row is hidden when the banner is off', (
    tester,
  ) async {
    await pumpSheet(tester, environment: AppEnvironment.prod());

    expect(row('Floating log pill'), findsNothing);
  });
}
