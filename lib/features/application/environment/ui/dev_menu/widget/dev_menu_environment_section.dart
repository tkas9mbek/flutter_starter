import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/features/application/environment/model/app_environment.dart';
import 'package:starter/features/application/environment/ui/dev_menu/widget/dev_menu_section.dart';
import 'package:starter/features/application/environment/ui/switcher/bloc/environment_cubit.dart';
import 'package:starter_uikit/widgets/dialogs/bottom_sheet_screen.dart';
import 'package:starter_uikit/widgets/dialogs/dropdown_bottom_sheet.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';

class DevMenuEnvironmentSection extends StatelessWidget {
  const DevMenuEnvironmentSection({super.key});

  void openEnvironmentSettings(BuildContext context) {
    final envCubit = context.read<EnvironmentCubit>();

    final environments = [
      AppEnvironment.mock(),
      AppEnvironment.dev(),
      AppEnvironment.prod(),
    ];

    unawaited(
      BottomSheetScreen.show(
        context: context,
        isDismissible: false,
        builder: (_) => DropdownBottomSheet<AppEnvironment>(
          options: environments,
          selected: envCubit.state,
          optionLabelBuilder: (env) => '${env.name} ${env.baseApiUrl}',
        ),
      ).then((selectedEnvironment) {
        if (selectedEnvironment != null && context.mounted) {
          unawaited(envCubit.setEnvironment(selectedEnvironment));
        }
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EnvironmentCubit, AppEnvironment>(
      builder: (context, env) => DevMenuSection(
        title: 'Environment',
        children: [
          AppListTile(
            title: env.name,
            subtitle: env.baseApiUrl,
            onTap: () => openEnvironmentSettings(context),
          ),
        ],
      ),
    );
  }
}
