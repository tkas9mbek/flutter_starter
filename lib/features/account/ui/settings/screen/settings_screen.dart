import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:starter/core/preferences/ui/language/widget/language_settings_tile.dart';
import 'package:starter/core/preferences/ui/theme/widget/theme_settings_tile.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/ui/sheet/widget/teaching_button.dart';
import 'package:starter/features/account/ui/settings/widget/about_settings_section.dart';
import 'package:starter/features/account/ui/settings/widget/section_header.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/widgets/app_bar/title_app_bar.dart';
import 'package:starter_uikit/widgets/misc/grouped_rows_card.dart';

@RoutePage()
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);

    return Scaffold(
      appBar: TitleAppBar(
        title: localizer.settings,
        actions: const [TeachingButton(screen: TeachingScreen.settings)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionHeader(title: localizer.appearance),
          const SizedBox(height: 8),
          const GroupedRowsCard(children: [ThemeSettingsTile()]),
          const SizedBox(height: 24),
          SectionHeader(title: localizer.language),
          const SizedBox(height: 8),
          const GroupedRowsCard(children: [LanguageSettingsTile()]),
          const SizedBox(height: 24),
          SectionHeader(title: localizer.about),
          const SizedBox(height: 8),
          const AboutSettingsSection(),
        ],
      ),
    );
  }
}
