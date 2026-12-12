import 'dart:async';

import 'package:flutter/material.dart';
import 'package:starter/core/global/global_variables.dart';
import 'package:starter/core/teaching/model/teaching_catalog.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/ui/sheet/widget/teaching_sheet.dart';
import 'package:starter/features/application/environment/model/app_environment.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/media/svg_icon.dart';

/// App-bar "Why?" button for [screen]; renders nothing outside dev builds.
class TeachingButton extends StatelessWidget {
  const TeachingButton({required this.screen, super.key});

  final TeachingScreen screen;

  void openSheet(BuildContext context) => unawaited(
    TeachingSheet.show(
      context,
      teachings: TeachingCatalog.forScreen(screen),
      showAllPatterns: screen != TeachingScreen.patterns,
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (!getIt<AppEnvironment>().showBanner) {
      return const SizedBox.shrink();
    }

    final theme = ThemeProvider.of(context).theme;

    return IconButton(
      tooltip: 'Why is this built this way?',
      icon: SvgIcon(UiSvgIcons.infoCircle, color: theme.textPrimary),
      onPressed: () => openSheet(context),
    );
  }
}
