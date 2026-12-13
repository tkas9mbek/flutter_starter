import 'package:flutter/material.dart';
import 'package:starter_uikit/theme/app_theme.dart';

enum ThemeModeOption {
  light,
  dark,
  system;

  // The stored value is the enum name; anything unknown falls back to system.
  factory ThemeModeOption.fromName(String? name) =>
      values.asNameMap()[name] ?? ThemeModeOption.system;

  ThemeMode get themeMode => switch (this) {
    ThemeModeOption.light => ThemeMode.light,
    ThemeModeOption.dark => ThemeMode.dark,
    ThemeModeOption.system => ThemeMode.system,
  };

  AppTheme resolveTheme(Brightness systemBrightness) => switch (this) {
    ThemeModeOption.light => AppTheme.light(),
    ThemeModeOption.dark => AppTheme.dark(),
    ThemeModeOption.system =>
      systemBrightness == Brightness.dark ? AppTheme.dark() : AppTheme.light(),
  };
}
