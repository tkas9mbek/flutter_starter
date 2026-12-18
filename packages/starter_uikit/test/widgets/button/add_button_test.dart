import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_uikit/widgets/button/add_button.dart';

import '../../support/pump_app.dart';

void main() => group('AddButton', () {
  testWidgets('fires onPressed on tap', (tester) async {
    var pressed = 0;

    await tester.pumpApp(
      AddButton(tooltip: 'Add item', onPressed: () => pressed++),
    );
    await tester.tap(find.byType(AddButton));

    expect(pressed, 1);
  });

  testWidgets('carries the tooltip', (tester) async {
    await tester.pumpApp(AddButton(tooltip: 'Add item', onPressed: () {}));

    expect(find.byTooltip('Add item'), findsOneWidget);
  });

  testWidgets('is disabled without onPressed', (tester) async {
    await tester.pumpApp(const AddButton(tooltip: 'Add item', onPressed: null));

    final button = tester.widget<FloatingActionButton>(
      find.byType(FloatingActionButton),
    );

    expect(button.onPressed, isNull);
  });

  testWidgets('stays flat in every state', (tester) async {
    await tester.pumpApp(AddButton(tooltip: 'Add item', onPressed: () {}));

    final button = tester.widget<FloatingActionButton>(
      find.byType(FloatingActionButton),
    );

    expect([
      button.elevation,
      button.focusElevation,
      button.hoverElevation,
      button.highlightElevation,
      button.disabledElevation,
    ], everyElement(0));
  });
});
