import 'package:flutter/material.dart';
import 'package:starter/features/application/environment/ui/dev_menu/widget/dev_menu_environment_section.dart';
import 'package:starter/features/application/environment/ui/dev_menu/widget/dev_menu_language_section.dart';
import 'package:starter/features/application/environment/ui/dev_menu/widget/dev_menu_log_pill_section.dart';
import 'package:starter/features/application/environment/ui/dev_menu/widget/dev_menu_patterns_section.dart';
import 'package:starter/features/application/environment/ui/dev_menu/widget/dev_menu_text_scale_section.dart';
import 'package:starter/features/application/environment/ui/dev_menu/widget/dev_menu_theme_section.dart';
import 'package:starter/features/application/environment/ui/dev_menu/widget/dev_menu_tools_section.dart';
import 'package:starter_uikit/widgets/dialogs/bottom_sheet_screen.dart';

/// The hidden developer menu; labels stay English, only devs and QA see it.
class DevMenuSheet extends StatelessWidget {
  const DevMenuSheet({super.key});

  static Future<void> show(BuildContext context) => BottomSheetScreen.show(
    context: context,
    builder: (_) => const DevMenuSheet(),
  );

  @override
  Widget build(BuildContext context) {
    return const BottomSheetScreen(
      title: 'Dev Menu',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DevMenuEnvironmentSection(),
          DevMenuThemeSection(),
          DevMenuLanguageSection(),
          DevMenuTextScaleSection(),
          DevMenuLogPillSection(),
          DevMenuToolsSection(),
          DevMenuPatternsSection(),
        ],
      ),
    );
  }
}
