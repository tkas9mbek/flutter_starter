import 'package:flutter/material.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/misc/grouped_rows_card.dart';

/// A titled group of dev-menu rows.
class DevMenuSection extends StatelessWidget {
  const DevMenuSection({
    required this.title,
    required this.children,
    super.key,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final textStyles = ThemeProvider.of(context).textStyles;

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: textStyles.mediumBody13.copyWith(color: theme.textSecondary),
          ),
          const SizedBox(height: 8),
          GroupedRowsCard(children: children),
        ],
      ),
    );
  }
}
