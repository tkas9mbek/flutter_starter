import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/core/preferences/ui/language/widget/language_settings_tile.dart';
import 'package:starter/core/preferences/ui/theme/widget/theme_settings_tile.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/ui/sheet/widget/teaching_button.dart';
import 'package:starter/features/account/ui/profile/widget/about_settings_section.dart';
import 'package:starter/features/account/ui/profile/widget/profile_user_section.dart';
import 'package:starter/features/auth/ui/session/bloc/auth_bloc.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/widgets/app_bar/title_app_bar.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';
import 'package:starter_uikit/widgets/misc/grouped_rows_card.dart';
import 'package:starter_uikit/widgets/text/section_label.dart';

@RoutePage()
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);

    return Scaffold(
      appBar: TitleAppBar(
        title: localizer.profile,
        actions: const [TeachingButton(screen: TeachingScreen.profile)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Only this block waits for the user, so preferences and logout work while it loads or fails.
          const ProfileUserSection(),
          const SizedBox(height: 24),
          SectionLabel(
            localizer.preferences,
            padding: const EdgeInsets.only(bottom: 8),
          ),
          const GroupedRowsCard(
            children: [ThemeSettingsTile(), LanguageSettingsTile()],
          ),
          const SizedBox(height: 24),
          SectionLabel(
            localizer.about,
            padding: const EdgeInsets.only(bottom: 8),
          ),
          const AboutSettingsSection(),
          const SizedBox(height: 24),
          GroupedRowsCard(
            children: [
              AppListTile(
                title: localizer.toLogout,
                danger: true,
                onTap: () => context.read<AuthBloc>().add(
                  const AuthEvent.logoutRequested(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
