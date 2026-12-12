import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/features/application/environment/ui/dev_menu/widget/dev_menu_option_tile.dart';
import 'package:starter/features/application/environment/ui/dev_menu/widget/dev_menu_section.dart';
import 'package:starter/features/settings/model/theme_mode_option.dart';
import 'package:starter/features/settings/ui/theme/bloc/theme_cubit.dart';

class DevMenuThemeSection extends StatelessWidget {
  const DevMenuThemeSection({super.key});

  static const _titles = {
    ThemeModeOption.system: 'System',
    ThemeModeOption.light: 'Light',
    ThemeModeOption.dark: 'Dark',
  };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeModeOption>(
      builder: (context, current) => DevMenuSection(
        title: 'Theme',
        children: [
          for (final MapEntry(key: option, value: title)
              in _titles.entries) ...[
            DevMenuOptionTile(
              title: title,
              selected: option == current,
              onTap: () =>
                  context.read<ThemeCubit>().setThemeModeOption(option),
            ),
          ],
        ],
      ),
    );
  }
}
