import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter/core/environment/model/app_environment.dart';
import 'package:starter/core/global/global_variables.dart';
import 'package:starter/core/teaching/model/teaching_catalog.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/ui/patterns/screen/patterns_screen.dart';
import 'package:starter/core/teaching/ui/patterns/widget/pattern_tile.dart';
import 'package:starter/core/teaching/ui/sheet/widget/teaching_button.dart';
import 'package:starter/core/teaching/ui/sheet/widget/teaching_sheet.dart';

import '../../support/environment.dart';
import '../../support/pump.dart';

void main() {
  setUp(() => useEnvironment(AppEnvironment.mock()));

  tearDown(() => getIt.unregister<AppEnvironment>());

  Future<void> pump(WidgetTester tester, Widget child) =>
      tester.pumpTall(wrapWidget(child));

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
}
