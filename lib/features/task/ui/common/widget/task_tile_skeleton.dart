import 'package:flutter/material.dart';
import 'package:starter_uikit/theme/app_radii.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/status/skeleton_loader.dart';

// Mirrors TaskListItemTile's title, time-range subtitle and status pill; wrap it in a SkeletonLoader.
class TaskTileSkeleton extends StatelessWidget {
  const TaskTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final textStyles = ThemeProvider.of(context).textStyles;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonText(width: 160, style: textStyles.mediumBody16),
                  const SizedBox(height: 2),
                  SkeletonText(width: 96, style: textStyles.regularBody13),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const SkeletonBox(width: 88, height: 20, radius: AppRadii.sm),
          ],
        ),
      ),
    );
  }
}
