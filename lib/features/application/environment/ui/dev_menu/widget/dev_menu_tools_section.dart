import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:request_logger/screen/request_log_list_screen.dart';
import 'package:starter/features/application/environment/model/app_environment.dart';
import 'package:starter/features/application/environment/ui/dev_menu/widget/dev_menu_section.dart';
import 'package:starter/features/application/environment/ui/switcher/bloc/environment_cubit.dart';
import 'package:starter_uikit/example/screens/application.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';

class DevMenuToolsSection extends StatelessWidget {
  const DevMenuToolsSection({super.key});

  void openRequestLog(BuildContext context) {
    unawaited(
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(builder: (_) => const RequestLogListScreen()),
      ),
    );
  }

  /// Pushes the self-contained UIKit example gallery as a full-screen
  /// route on the root navigator, isolated from the running app's own
  /// router/localization/theme.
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
