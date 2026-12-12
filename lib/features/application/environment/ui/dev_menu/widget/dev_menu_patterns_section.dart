import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/core/router/app_router.dart';
import 'package:starter/features/application/environment/model/app_environment.dart';
import 'package:starter/features/application/environment/ui/dev_menu/widget/dev_menu_section.dart';
import 'package:starter/features/application/environment/ui/switcher/bloc/environment_cubit.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';

class DevMenuPatternsSection extends StatelessWidget {
  const DevMenuPatternsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EnvironmentCubit, AppEnvironment>(
      builder: (context, env) {
        // Same gate as the Settings row and the Why buttons on the screen it opens.
        if (!env.showBanner) {
          return const SizedBox.shrink();
        }

        return DevMenuSection(
          title: 'Learn',
          children: [
            AppListTile(
              title: 'Patterns',
              // The root copy of PatternsRoute, so it opens before sign-in.
              onTap: () =>
                  unawaited(context.router.push(const PatternsRoute())),
            ),
          ],
        );
      },
    );
  }
}
