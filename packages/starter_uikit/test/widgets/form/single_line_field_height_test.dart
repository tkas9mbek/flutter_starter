import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/theme/app_text_styles.dart';
import 'package:starter_uikit/theme/app_theme.dart';
import 'package:starter_uikit/theme/theme_data_from_theme.dart';
import 'package:starter_uikit/widgets/form/app_date_picker_field.dart';
import 'package:starter_uikit/widgets/form/app_dropdown_field.dart';
import 'package:starter_uikit/widgets/form/app_text_field.dart';
import 'package:starter_uikit/widgets/form/app_time_picker_field.dart';
import 'package:starter_uikit/widgets/form/controller_text_field.dart';
import 'package:starter_uikit/widgets/form/country/country_code.dart';
import 'package:starter_uikit/widgets/form/country/country_code_field.dart';
import 'package:starter_uikit/widgets/form/otp_code_field.dart';
import 'package:starter_uikit/widgets/media/svg_icon.dart';

import '../../support/pump_app.dart';

const _fieldHeight = 52.0;
const _searchIcon = SvgIcon(UiSvgIcons.searchGlyph, size: 20);
const _kyrgyzstan = CountryCode(
  name: 'Kyrgyzstan',
  dialCode: '+996',
  flag: '🇰🇬',
);

final _textFields = <String, Widget Function(TextEditingController)>{
  'ControllerTextField': (controller) =>
      ControllerTextField(controller: controller),
  'ControllerTextField with a hint': (controller) =>
      ControllerTextField(controller: controller, hint: 'Search'),
  'ControllerTextField with a label': (controller) =>
      ControllerTextField(controller: controller, label: 'Name'),
  'ControllerTextField with a label and a hint': (controller) =>
      ControllerTextField(controller: controller, label: 'Name', hint: 'Bob'),
  'ControllerTextField with a prefix icon': (controller) => ControllerTextField(
    controller: controller,
    hint: 'Search',
    prefixIcon: _searchIcon,
  ),
  'ControllerTextField with a text prefix': (controller) =>
      ControllerTextField(controller: controller, prefix: const Text('+996')),
  'ControllerTextField with a clear button': (controller) =>
      ControllerTextField(controller: controller, hasClearButton: true),
  'ControllerTextField loading': (controller) =>
      ControllerTextField(controller: controller, loading: true),
  'ControllerTextField with an eye toggle': (controller) =>
      ControllerTextField(controller: controller, canObscureText: true),
  'ControllerTextField with a counter': (controller) =>
      ControllerTextField(controller: controller, maxLength: 20),
  'ControllerTextField with everything': (controller) => ControllerTextField(
    controller: controller,
    label: 'Search',
    hint: 'Anything',
    prefixIcon: _searchIcon,
    hasClearButton: true,
    maxLength: 20,
  ),
  'AppTextField': (_) => const AppTextField(name: 'field'),
  'AppTextField with a hint': (_) =>
      const AppTextField(name: 'field', hint: 'Email'),
  'AppTextField with a label': (_) =>
      const AppTextField(name: 'field', label: 'Email'),
  'AppTextField with a label and a hint': (_) =>
      const AppTextField(name: 'field', label: 'Email', hint: 'a@b.c'),
  'AppTextField with a text prefix': (_) =>
      const AppTextField(name: 'field', label: 'Phone', prefix: Text('+996')),
  'AppTextField with a country code': (_) => AppTextField(
    name: 'field',
    hint: 'Phone number',
    prefixWidget: CountryCodeField(
      countries: const [_kyrgyzstan],
      selected: _kyrgyzstan,
      onChanged: (_) {},
    ),
  ),
  'AppTextField with a clear button': (_) =>
      const AppTextField(name: 'field', label: 'Email', hasClearButton: true),
  'AppTextField loading': (_) =>
      const AppTextField(name: 'field', label: 'Email', loading: true),
  'AppTextField with an eye toggle': (_) => const AppTextField(
    name: 'field',
    label: 'Password',
    canObscureText: true,
  ),
  'AppTextField with an error': (_) => AppTextField(
    name: 'field',
    label: 'Email',
    validators: [(_) => 'Required'],
  ),
};

final _pickerFields = <String, Widget>{
  'AppDatePickerField': const AppDatePickerField(name: 'field', label: 'Due'),
  'AppTimePickerField': const AppTimePickerField(
    name: 'field',
    label: 'Remind at',
  ),
  'AppDropdownField': const AppDropdownField<String>(
    name: 'field',
    label: 'Fruit',
    options: ['apple', 'pear'],
  ),
};

final _pickerValues = <String, Object>{
  'AppDatePickerField': DateTime(2026, 3, 4),
  'AppTimePickerField': const TimeOfDay(hour: 9, minute: 30),
  'AppDropdownField': 'apple',
};

Finder get _box => find
    .ancestor(
      of: find.byType(TextField),
      matching: find.byType(AnimatedContainer),
    )
    .first;

void main() {
  late TextEditingController controller;

  setUp(() => controller = TextEditingController());
  tearDown(() => controller.dispose());

  // A spinner never settles, so the field gets a fixed time to finish its own animations.
  Future<void> pumpField(
    WidgetTester tester,
    Widget field, {
    Map<String, Object> initialValue = const {},
    ThemeData? theme,
  }) async {
    final form = FormBuilder(
      initialValue: initialValue,
      autovalidateMode: AutovalidateMode.always,
      child: Padding(padding: const EdgeInsets.all(16), child: field),
    );

    await tester.pumpApp(
      theme == null ? form : Theme(data: theme, child: form),
      settle: false,
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> settle(WidgetTester tester) =>
      tester.pump(const Duration(milliseconds: 300));

  group('a single-line field is $_fieldHeight px tall at text scale 1', () {
    for (final MapEntry(key: name, value: build) in _textFields.entries) {
      testWidgets('$name, empty and unfocused', (tester) async {
        await pumpField(tester, build(controller));

        expect(tester.getSize(_box).height, _fieldHeight);
      });

      testWidgets('$name, focused with text', (tester) async {
        await pumpField(tester, build(controller));

        await tester.enterText(find.byType(TextField), 'Text');
        await settle(tester);

        expect(tester.getSize(_box).height, _fieldHeight);
      });

      testWidgets('$name, unfocused with text', (tester) async {
        await pumpField(tester, build(controller));

        await tester.enterText(find.byType(TextField), 'Text');
        FocusManager.instance.primaryFocus?.unfocus();
        await settle(tester);

        expect(tester.getSize(_box).height, _fieldHeight);
      });
    }

    for (final MapEntry(key: name, value: field) in _pickerFields.entries) {
      testWidgets('$name, empty', (tester) async {
        await pumpField(tester, field);

        expect(tester.getSize(_box).height, _fieldHeight);
      });

      testWidgets('$name, with a value', (tester) async {
        await pumpField(
          tester,
          field,
          initialValue: {'field': _pickerValues[name]!},
        );

        expect(tester.getSize(_box).height, _fieldHeight);
      });
    }
  });

  group('under the uikit theme the app ships', () {
    final theme = themeDataFromTheme(
      theme: AppTheme.light(),
      textStyles: AppTextStyles(AppTheme.light()),
    );

    for (final MapEntry(key: name, value: build) in _textFields.entries) {
      testWidgets('$name stays $_fieldHeight px tall', (tester) async {
        await pumpField(tester, build(controller), theme: theme);

        expect(tester.getSize(_box).height, _fieldHeight);

        await tester.enterText(find.byType(TextField), 'Text');
        await settle(tester);

        expect(tester.getSize(_box).height, _fieldHeight);
      });
    }
  });

  group('a field grows past $_fieldHeight px', () {
    testWidgets('when it shows several lines', (tester) async {
      controller.text = 'one\ntwo\nthree';

      await pumpField(
        tester,
        ControllerTextField(controller: controller, maxLines: 5, minLines: 3),
      );

      expect(tester.getSize(_box).height, greaterThan(_fieldHeight));
    });

    testWidgets('at a large text scale, without clipping the text', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      controller.text = 'Text';

      await pumpField(
        tester,
        ControllerTextField(controller: controller, label: 'Name'),
      );

      final box = tester.getRect(_box);
      final text = tester.getRect(find.byType(EditableText));

      expect(box.height, greaterThan(_fieldHeight));
      expect(text.top, greaterThanOrEqualTo(box.top));
      expect(text.bottom, lessThanOrEqualTo(box.bottom));
    });
  });

  group('prefixes', () {
    testWidgets(
      'a prefix icon is centred, 8 px before the hint, while empty and unfocused',
      (tester) async {
        await pumpField(
          tester,
          ControllerTextField(
            controller: controller,
            hint: 'Search',
            prefixIcon: _searchIcon,
          ),
        );

        final icon = find.byType(SvgIcon);
        final faded = tester.widgetList<AnimatedOpacity>(
          find.ancestor(of: icon, matching: find.byType(AnimatedOpacity)),
        );

        expect(faded.every((fade) => fade.opacity == 1), isTrue);
        expect(
          tester.getCenter(icon).dy,
          moreOrLessEquals(tester.getCenter(_box).dy, epsilon: 0.5),
        );
        expect(
          tester.getTopLeft(find.text('Search')).dx -
              tester.getTopRight(icon).dx,
          8,
        );
      },
    );

    // The prefix and the input share the 14/17 body style, so equal line boxes mean a shared baseline.
    testWidgets('a text prefix sits on the input text baseline', (
      tester,
    ) async {
      await pumpField(
        tester,
        ControllerTextField(controller: controller, prefix: const Text('+996')),
      );

      await tester.enterText(find.byType(TextField), '555');
      await settle(tester);

      expect(
        tester.getRect(find.text('+996')).bottom,
        moreOrLessEquals(
          tester.getRect(find.byType(EditableText)).bottom,
          epsilon: 0.5,
        ),
      );
    });
  });

  testWidgets('OTP boxes stay 48 x 52 and show the whole digit', (
    tester,
  ) async {
    await tester.pumpApp(OtpCodeField(onCompleted: (_) {}));

    await tester.enterText(find.byType(TextField).first, '7');
    await tester.pumpAndSettle();

    final box = tester.getRect(find.byType(TextField).first);
    final digit = tester.getRect(find.byType(EditableText).first);

    expect(box.size, const Size(48, 52));
    expect(digit.top, greaterThanOrEqualTo(box.top));
    expect(digit.bottom, lessThanOrEqualTo(box.bottom));
  });
}
