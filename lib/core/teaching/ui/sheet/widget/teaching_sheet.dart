import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:starter/core/router/app_router.dart';
import 'package:starter/core/teaching/model/teaching.dart';
import 'package:starter/core/teaching/ui/sheet/widget/teaching_card.dart';
import 'package:starter_uikit/widgets/dialogs/bottom_sheet_screen.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';
import 'package:starter_uikit/widgets/misc/grouped_rows_card.dart';

/// Explains why a screen is built the way it is; shown only in dev builds.
class TeachingSheet extends StatelessWidget {
  const TeachingSheet({
    required this.teachings,
    this.showAllPatterns = true,
    super.key,
  });

  final List<Teaching> teachings;

  /// False when the sheet is opened from the Patterns screen itself.
  final bool showAllPatterns;

  static Future<void> show(
    BuildContext context, {
    required List<Teaching> teachings,
    bool showAllPatterns = true,
  }) => BottomSheetScreen.show(
    context: context,
    builder: (_) =>
        TeachingSheet(teachings: teachings, showAllPatterns: showAllPatterns),
  );

  void openPatterns(BuildContext context) {
    final router = context.router;
    Navigator.of(context).pop();
    unawaited(router.push(const PatternsRoute()));
  }

  @override
  Widget build(BuildContext context) {
    return BottomSheetScreen(
      title: 'Why is this built this way?',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final teaching in teachings) ...[
            const SizedBox(height: 16),
            TeachingCard(teaching: teaching),
          ],
          if (showAllPatterns) ...[
            const SizedBox(height: 16),
            GroupedRowsCard(
              children: [
                AppListTile(
                  title: 'All patterns',
                  onTap: () => openPatterns(context),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
