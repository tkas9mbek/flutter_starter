import 'package:flutter/material.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/misc/app_card.dart';
import 'package:starter_uikit/widgets/status/app_shimmer.dart';

// Mirrors NotesFeedList: a day header over cards with an icon, title and subtitle.
class NotesFeedLoadingSkeleton extends StatelessWidget {
  const NotesFeedLoadingSkeleton({super.key});

  static const _rows = 6;

  @override
  Widget build(BuildContext context) {
    final textStyles = ThemeProvider.of(context).textStyles;

    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: AppShimmer(
            child: AppShimmerText(width: 96, style: textStyles.mediumBody13),
          ),
        ),
        for (var row = 0; row < _rows; row++) ...[
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: AppCard(child: AppShimmer(child: _TileSkeleton())),
          ),
        ],
      ],
    );
  }
}

class _TileSkeleton extends StatelessWidget {
  const _TileSkeleton();

  @override
  Widget build(BuildContext context) {
    final textStyles = ThemeProvider.of(context).textStyles;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          const AppShimmerCircle(size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppShimmerText(width: 160, style: textStyles.mediumBody16),
                const SizedBox(height: 2),
                AppShimmerText(width: 96, style: textStyles.regularBody13),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
