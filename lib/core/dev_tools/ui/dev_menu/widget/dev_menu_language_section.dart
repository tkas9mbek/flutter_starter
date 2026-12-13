import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/core/dev_tools/ui/dev_menu/widget/dev_menu_option_tile.dart';
import 'package:starter/core/dev_tools/ui/dev_menu/widget/dev_menu_section.dart';
import 'package:starter/core/preferences/model/language_option.dart';
import 'package:starter/core/preferences/ui/language/bloc/language_cubit.dart';

class DevMenuLanguageSection extends StatelessWidget {
  const DevMenuLanguageSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LanguageCubit, LanguageOption>(
      builder: (context, current) => DevMenuSection(
        title: 'Language',
        children: [
          for (final option in languageOptionsAvailable) ...[
            DevMenuOptionTile(
              title: option.name,
              selected: option.code == current.code,
              onTap: () =>
                  context.read<LanguageCubit>().setLanguageOption(option),
            ),
          ],
        ],
      ),
    );
  }
}
