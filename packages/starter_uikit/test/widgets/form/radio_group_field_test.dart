import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_uikit/widgets/form/radio_group_field.dart';
import 'package:starter_uikit/widgets/misc/bordered_card.dart';

import '../../support/pump_app.dart';

void main() {
  bool isSelected(WidgetTester tester, String label) => tester
      .widget<BorderedCard>(
        find.ancestor(
          of: find.text(label),
          matching: find.byType(BorderedCard),
        ),
      )
      .selected;

  group('RadioGroupField', () {
    testWidgets('tapping a row selects it and reports onChanged', (
      tester,
    ) async {
      final formKey = GlobalKey<FormBuilderState>();
      final changes = <String?>[];

      await tester.pumpApp(
        FormBuilder(
          key: formKey,
          child: RadioGroupField<String>(
            name: 'choice',
            options: const ['a', 'b'],
            selected: 'a',
            onChanged: changes.add,
          ),
        ),
      );

      expect(isSelected(tester, 'a'), isTrue);

      await tester.tap(find.text('b'));
      await tester.pump();

      expect(changes, ['b']);
      expect(formKey.currentState!.fields['choice']!.value, 'b');
      expect(isSelected(tester, 'a'), isFalse);
      expect(isSelected(tester, 'b'), isTrue);
    });

    testWidgets('a failing validator shows its error under the group', (
      tester,
    ) async {
      final formKey = GlobalKey<FormBuilderState>();

      await tester.pumpApp(
        FormBuilder(
          key: formKey,
          child: RadioGroupField<String>(
            name: 'choice',
            options: const ['a', 'b'],
            validator: (value) => value == null ? 'Pick one' : null,
          ),
        ),
      );

      expect(formKey.currentState!.saveAndValidate(), isFalse);
      await tester.pumpAndSettle();

      expect(tester.fadeOpacityOf(find.text('* Pick one')), 1);

      await tester.tap(find.text('a'));
      formKey.currentState!.validate();
      await tester.pumpAndSettle();

      expect(find.text('* Pick one'), findsNothing);
    });
  });
}
