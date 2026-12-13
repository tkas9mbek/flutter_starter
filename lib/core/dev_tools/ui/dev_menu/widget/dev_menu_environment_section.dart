import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/core/dev_tools/ui/dev_menu/widget/dev_menu_section.dart';
import 'package:starter/core/environment/model/app_environment.dart';
import 'package:starter/core/environment/ui/switcher/bloc/environment_cubit.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_uikit/widgets/dialogs/bottom_sheet_screen.dart';
import 'package:starter_uikit/widgets/dialogs/dropdown_bottom_sheet.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';
import 'package:starter_uikit/widgets/status/notification_snack_bar.dart';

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
      ).then((selectedEnvironment) async {
        if (selectedEnvironment != null && context.mounted) {
          await switchEnvironment(context, envCubit, selectedEnvironment);
        }
      }),
    );
  }

  Future<void> switchEnvironment(
    BuildContext context,
    EnvironmentCubit envCubit,
    AppEnvironment environment,
  ) async {
    try {
      await envCubit.setEnvironment(environment);
    } on AppException catch (exception) {
      if (!context.mounted) {
        return;
      }

      if (environment.hasPlaceholderHost) {
        return NotificationSnackBar.show(
          context,
          NotificationSnackBar.error(
            text:
                'Replace the example.com hosts in CoreConsts before '
                'switching to ${environment.name}.',
          ),
        );
      }

      NotificationSnackBar.showExceptionMessage(context, exception: exception);
    }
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
