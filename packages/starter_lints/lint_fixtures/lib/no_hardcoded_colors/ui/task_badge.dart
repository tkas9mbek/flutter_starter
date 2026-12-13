import 'package:starter_lints_fixtures/no_hardcoded_colors/theme/color.dart';
import 'package:starter_lints_fixtures/no_hardcoded_colors/theme/color.dart'
    as palette;

class TaskBadge {
  // expect_lint: no_hardcoded_colors
  final raw = const Color(0xFF0066CC);

  // expect_lint: no_hardcoded_colors
  final material = Colors.red;

  // expect_lint: no_hardcoded_colors
  final cupertino = CupertinoColors.systemBlue;

  // expect_lint: no_hardcoded_colors
  final prefixed = palette.Colors.red;

  // expect_lint: no_hardcoded_colors
  final fromPalette = AppColors.blue500;

  // Good: transparent is the one palette color allowed outside the theme.
  final clear = AppColors.transparent;
}
