import 'package:flutter/material.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/media/svg_icon.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';

/// A single-choice dev-menu row: a tick marks the [selected] option.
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

    return AppListTile(
      title: title,
      onTap: onTap,
      // An empty slot of the tick's width keeps AppListTile's chevron away.
      trailing: selected
          ? SvgIcon(UiSvgIcons.tickMark, size: 20, color: theme.accent)
          : const SizedBox(width: 20),
    );
  }
}
