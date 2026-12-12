import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:request_logger/screen/request_log_list_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:starter/core/global/storage_keys.dart';
import 'package:starter/features/application/environment/model/app_environment.dart';
import 'package:starter/features/application/environment/ui/dev_menu/widget/dev_menu_sheet.dart';
import 'package:starter/features/settings/model/theme_mode_option.dart';
import 'package:starter/features/settings/ui/language/bloc/language_cubit.dart';
import 'package:starter/features/settings/ui/theme/bloc/theme_cubit.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/dialogs/dropdown_bottom_sheet.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';

import '../../../support/pump.dart';
import '../support/dev_menu_providers.dart';

void main() {
  late SharedPreferences preferences;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      SharedPreferencesKeys.themeMode: 'light',
      SharedPreferencesKeys.languageCode: 'en',
    });
    preferences = await SharedPreferences.getInstance();
  });

  // Rows push routes, so the theme and the cubits must sit above the app.
  Future<BuildContext> pumpSheet(
    WidgetTester tester, {
    AppEnvironment? environment,
  }) async {
    await tester.pumpTall(
      ThemeProvider(
        child: provideDevMenuCubits(
          preferences: preferences,
          environment: environment,
          child: wrapApp(const DevMenuSheet()),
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
  });

  testWidgets('request log row is hidden when the banner is off', (
    tester,
  ) async {
    await pumpSheet(tester, environment: AppEnvironment.prod());

    expect(row('Request log'), findsNothing);
    expect(row('UI Kit Examples'), findsOneWidget);
  });
}
