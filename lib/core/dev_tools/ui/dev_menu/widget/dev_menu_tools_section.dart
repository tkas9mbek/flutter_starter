import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:request_logger/controller/request_logger.dart';
import 'package:starter/core/dev_tools/ui/dev_menu/widget/dev_menu_section.dart';
import 'package:starter/core/environment/model/app_environment.dart';
import 'package:starter/core/environment/ui/switcher/bloc/environment_cubit.dart';
import 'package:starter_uikit/example/screens/application.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';

class DevMenuToolsSection extends StatelessWidget {
  const DevMenuToolsSection({super.key});

  // Through the shared navigation, so the banner pill closes this log too.
  void openRequestLog(BuildContext context) => unawaited(
    RequestLogger.instance.navigation.open(
      Navigator.of(context, rootNavigator: true),
    ),
  );

  // On the root navigator, so the gallery stays isolated from the app's own router, localization and theme.
  void openUikitExamples(BuildContext context) {
    unawaited(
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(builder: (_) => const TestingApplication()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EnvironmentCubit, AppEnvironment>(
      builder: (context, env) => DevMenuSection(
        title: 'Tools',
        children: [
          // Requests are captured only where the banner shows.
          if (env.showBanner) ...[
            AppListTile(
              title: 'Request log',
              onTap: () => openRequestLog(context),
            ),
          ],
          AppListTile(
            title: 'UI Kit Examples',
            onTap: () => openUikitExamples(context),
          ),
        ],
      ),
    );
  }
}
