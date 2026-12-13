import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter/features/settings/model/theme_mode_option.dart';

void main() {
  const themeModes = <ThemeModeOption, ThemeMode>{
    ThemeModeOption.light: ThemeMode.light,
    ThemeModeOption.dark: ThemeMode.dark,
    ThemeModeOption.system: ThemeMode.system,
  };

  themeModes.forEach(
    (option, expected) => test(
      'themeMode maps $option to $expected',
      () => expect(option.themeMode, expected),
    ),
  );

  const resolvedThemes = <(ThemeModeOption, Brightness), ThemeMode>{
    (ThemeModeOption.light, Brightness.dark): ThemeMode.light,
    (ThemeModeOption.dark, Brightness.light): ThemeMode.dark,
    (ThemeModeOption.system, Brightness.light): ThemeMode.light,
    (ThemeModeOption.system, Brightness.dark): ThemeMode.dark,
  };

  resolvedThemes.forEach(
    (input, expected) => test(
      'resolveTheme for ${input.$1} under ${input.$2} is $expected',
      () => expect(input.$1.resolveTheme(input.$2).themeMode, expected),
    ),
  );
}
