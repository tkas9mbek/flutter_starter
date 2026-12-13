import 'package:flutter/material.dart';
import 'package:starter/core/teaching/model/teaching.dart';
import 'package:starter/core/teaching/model/teaching_topic.dart';
import 'package:starter/core/teaching/ui/patterns/widget/pattern_tile.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/misc/grouped_rows_card.dart';

class PatternTopicSection extends StatelessWidget {
  const PatternTopicSection({
    required this.topic,
    required this.teachings,
    super.key,
  });

  final TeachingTopic topic;
  final List<Teaching> teachings;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final textStyles = ThemeProvider.of(context).textStyles;

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            topic.title,
            style: textStyles.mediumBody13.copyWith(color: theme.textSecondary),
          ),
          const SizedBox(height: 8),
          GroupedRowsCard(
            children: [
              for (final teaching in teachings) ...[
                PatternTile(teaching: teaching),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
