import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/dialogs/bottom_sheet_screen.dart';

import '../../support/pump_app.dart';

void main() {
  Future<void> openSheet(
    WidgetTester tester,
    Widget sheet, {
    bool isDismissible = true,
  }) async {
    await tester.pumpApp(
      Builder(
        builder: (context) => TextButton(
          onPressed: () => BottomSheetScreen.show<void>(
            context: context,
            isDismissible: isDismissible,
            builder: (_) => sheet,
          ),
          child: const Text('Open'),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  const body = Text('Body');

  group('BottomSheetScreen', () {
    testWidgets('shows the title, body and pinned bottomChild', (tester) async {
      await openSheet(
        tester,
        const BottomSheetScreen(
          title: 'Filters',
          bottomChild: Text('Apply'),
          child: body,
        ),
      );

      expect(find.text('Filters'), findsOneWidget);
      expect(find.text('Body'), findsOneWidget);
      expect(find.text('Apply'), findsOneWidget);
    });

    testWidgets('the close button pops the sheet by default', (tester) async {
      await openSheet(tester, const BottomSheetScreen(child: body));
      await tester.tap(find.text(tester.uikitL10n.back));
      await tester.pumpAndSettle();

      expect(find.text('Body'), findsNothing);
    });

    testWidgets('onClosePressed replaces the default pop', (tester) async {
      var closes = 0;

      await openSheet(
        tester,
        BottomSheetScreen(
          closeButtonText: 'Close',
          onClosePressed: () => closes++,
          child: body,
        ),
      );
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      expect(closes, 1);
      expect(find.text('Body'), findsOneWidget);
    });

    testWidgets('showCloseButton: false hides the close button', (
      tester,
    ) async {
      await openSheet(
        tester,
        const BottomSheetScreen(showCloseButton: false, child: body),
      );

      expect(find.text(tester.uikitL10n.back), findsNothing);
    });

    testWidgets('a barrier tap closes a dismissible sheet', (tester) async {
      await openSheet(tester, const BottomSheetScreen(child: body));
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      expect(find.text('Body'), findsNothing);
    });

    testWidgets('isDismissible: false ignores barrier taps and back', (
      tester,
    ) async {
      await openSheet(
        tester,
        const BottomSheetScreen(showCloseButton: false, child: body),
        isDismissible: false,
      );
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Body'), findsOneWidget);
    });

    testWidgets('dims the page with the translucent barrier token', (
      tester,
    ) async {
      await openSheet(tester, const BottomSheetScreen(child: body));

      final theme = ThemeProvider.of(tester.element(find.text('Body'))).theme;
      final barrier = tester.widget<AnimatedModalBarrier>(
        find.byType(AnimatedModalBarrier).last,
      );

      expect(barrier.color.value, theme.barrier);
    });
  });
}
