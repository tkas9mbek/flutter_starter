import 'package:flutter/material.dart';
import 'package:starter_uikit/theme/app_theme.dart';

enum ThemeModeOption {
  light,
  dark,
  system;

  factory ThemeModeOption.fromString(String? value) {
    switch (value) {
      case 'light':
        return ThemeModeOption.light;
      case 'dark':
        return ThemeModeOption.dark;
      case 'system':
        return ThemeModeOption.system;
      default:
        return ThemeModeOption.system;
    }
  }

  @override
  String toString() {
    switch (this) {
      case ThemeModeOption.light:
        return 'light';
      case ThemeModeOption.dark:
        return 'dark';
      case ThemeModeOption.system:
        return 'system';
    }
  }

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

const ThemeModeOption defaultThemeModeOption = ThemeModeOption.system;
