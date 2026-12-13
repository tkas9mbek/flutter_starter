import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_uikit/widgets/misc/animated_visibility.dart';

import '../../support/pump_app.dart';

void main() {
  Widget build({required bool visible}) =>
      AnimatedVisibility(visible: visible, child: const Text('Hint'));

  group('AnimatedVisibility', () {
    testWidgets('keeps the child in the tree and fades it with visible', (
      tester,
    ) async {
      await tester.pumpApp(build(visible: false));

      expect(find.text('Hint'), findsOneWidget);
      expect(tester.fadeOpacityOf(find.text('Hint')), 0);

      await tester.pumpApp(build(visible: true));

      expect(tester.fadeOpacityOf(find.text('Hint')), 1);
    });

    testWidgets('collapses its height while hidden', (tester) async {
      await tester.pumpApp(build(visible: false));

      final align = tester.widget<AnimatedAlign>(find.byType(AnimatedAlign));

      expect(align.heightFactor, 0);
    });
  });
}
