import 'package:flutter/material.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/media/svg_icon.dart';
import 'package:starter_uikit/widgets/misc/grouped_row.dart';

class DevMenuOptionTile extends StatelessWidget {
  const DevMenuOptionTile({
    required this.title,
    required this.onTap,
    this.selected = false,
    super.key,
  });

  final String title;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;

    return GroupedRow(
      title: title,
      onTap: onTap,
      // An empty slot of the tick's width keeps GroupedRow's chevron away.
      trailing: selected
          ? SvgIcon(UiSvgIcons.tickMark, size: 20, color: theme.accent)
          : const SizedBox(width: 20),
    );
  }
}
