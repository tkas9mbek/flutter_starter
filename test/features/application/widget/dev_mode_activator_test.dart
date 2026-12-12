import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:starter/features/application/environment/ui/dev_menu/widget/dev_menu_sheet.dart';
import 'package:starter/features/application/environment/ui/switcher/widget/dev_mode_activator.dart';
import 'package:starter_uikit/theme/theme_provider.dart';

import '../../../support/pump.dart';
import '../support/dev_menu_providers.dart';

void main() =>
    testWidgets('seven quick taps open the dev menu', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();

      // The sheet opens on a new route, so the theme and cubits sit above it.
      await tester.pumpTall(
        ThemeProvider(
          child: provideDevMenuCubits(
            preferences: preferences,
            child: wrapApp(const DevModeActivator(child: Text('Logo'))),
          ),
        ),
      );

      for (var i = 0; i < 7; i++) {
        await tester.tap(find.text('Logo'));
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();

      expect(find.byType(DevMenuSheet), findsOneWidget);
    });
