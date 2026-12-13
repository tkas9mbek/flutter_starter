import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/form/decoration/text_field_visual_state.dart';
import 'package:starter_uikit/widgets/form/otp_code_field.dart';

import '../../support/pump_app.dart';

void main() {
  Future<void> enterDigits(WidgetTester tester, String digits) async {
    for (var i = 0; i < digits.length; i++) {
      await tester.enterText(find.byType(TextField).at(i), digits[i]);
      await tester.pump();
    }
  }

  List<TextField> boxes(WidgetTester tester) =>
      tester.widgetList<TextField>(find.byType(TextField)).toList();

  group('OtpCodeField', () {
    testWidgets('renders one box per digit', (tester) async {
      await tester.pumpApp(OtpCodeField(length: 6, onCompleted: (_) {}));

      expect(find.byType(TextField), findsNWidgets(6));
    });

    testWidgets('onCompleted fires once with the full code', (tester) async {
      final codes = <String>[];

      await tester.pumpApp(OtpCodeField(onCompleted: codes.add));
      await enterDigits(tester, '1234');

      expect(codes, ['1234']);
    });

    testWidgets('onCompleted does not fire for a partial code', (tester) async {
      final codes = <String>[];

      await tester.pumpApp(OtpCodeField(onCompleted: codes.add));
      await enterDigits(tester, '123');

      expect(codes, isEmpty);
    });

    testWidgets('rejects non-digit input', (tester) async {
      await tester.pumpApp(OtpCodeField(onCompleted: (_) {}));
      await tester.enterText(find.byType(TextField).first, 'a');
      await tester.pump();

      final field = tester.widget<TextField>(find.byType(TextField).first);

      expect(field.controller!.text, isEmpty);
    });

    testWidgets('backspace in an empty box deletes the previous digit', (
      tester,
    ) async {
      await tester.pumpApp(OtpCodeField(onCompleted: (_) {}));
      await enterDigits(tester, '12');

      expect(boxes(tester)[2].focusNode!.hasFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pump();

      expect(boxes(tester)[1].controller!.text, isEmpty);
      expect(boxes(tester)[1].focusNode!.hasFocus, isTrue);
      expect(boxes(tester)[0].controller!.text, '1');
    });

    testWidgets('a pasted code fills every box and completes', (tester) async {
      final codes = <String>[];

      await tester.pumpApp(OtpCodeField(onCompleted: codes.add));
      await tester.enterText(find.byType(TextField).first, '1234');
      await tester.pump();

      expect(boxes(tester).map((box) => box.controller!.text), [
        '1',
        '2',
        '3',
        '4',
      ]);
      expect(codes, ['1234']);
    });

    testWidgets('typing into a filled box keeps only the new digit', (
      tester,
    ) async {
      await tester.pumpApp(OtpCodeField(onCompleted: (_) {}));
      await enterDigits(tester, '1');
      await tester.enterText(find.byType(TextField).first, '17');
      await tester.pump();

      expect(boxes(tester)[0].controller!.text, '7');
      expect(boxes(tester)[1].focusNode!.hasFocus, isTrue);
    });

    testWidgets('hasError outlines every box in the error color', (
      tester,
    ) async {
      await tester.pumpApp(OtpCodeField(hasError: true, onCompleted: (_) {}));

      final theme = ThemeProvider.of(
        tester.element(find.byType(OtpCodeField)),
      ).theme;
      final errorColor = TextFieldVisualState.error.borderColor(theme);

      for (final box in boxes(tester)) {
        expect(box.decoration!.enabledBorder!.borderSide.color, errorColor);
      }
    });

    testWidgets('a new length rebuilds the boxes', (tester) async {
      final codes = <String>[];

      await tester.pumpApp(OtpCodeField(onCompleted: codes.add));
      await tester.pumpApp(OtpCodeField(length: 6, onCompleted: codes.add));

      expect(find.byType(TextField), findsNWidgets(6));

      await enterDigits(tester, '123456');

      expect(codes, ['123456']);
    });

    testWidgets('onChanged reports every edit before onCompleted', (
      tester,
    ) async {
      final events = <String>[];

      await tester.pumpApp(
        OtpCodeField(
          onChanged: (code) => events.add('changed $code'),
          onCompleted: (code) => events.add('completed $code'),
        ),
      );
      await enterDigits(tester, '1234');
      await tester.enterText(find.byType(TextField).at(3), '');
      await tester.pump();

      expect(events, [
        'changed 1',
        'changed 12',
        'changed 123',
        'changed 1234',
        'completed 1234',
        'changed 123',
      ]);
    });

    testWidgets('controller.clear reports an empty code', (tester) async {
      final controller = OtpCodeFieldController();
      final codes = <String>[];

      await tester.pumpApp(
        OtpCodeField(
          controller: controller,
          onChanged: codes.add,
          onCompleted: (_) {},
        ),
      );
      await enterDigits(tester, '12');

      controller.clear();
      await tester.pump();

      expect(codes.last, isEmpty);
    });

    testWidgets('controller.clear empties every box', (tester) async {
      final controller = OtpCodeFieldController();

      await tester.pumpApp(
        OtpCodeField(controller: controller, onCompleted: (_) {}),
      );
      await enterDigits(tester, '1234');

      controller.clear();
      await tester.pump();

      for (final field in tester.widgetList<TextField>(
        find.byType(TextField),
      )) {
        expect(field.controller!.text, isEmpty);
      }
    });
  });
}
