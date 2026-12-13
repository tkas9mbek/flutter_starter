import 'package:flutter/material.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/media/svg_icon.dart';

/// Flat floating "+" button on a `primary` fill, with a localized [tooltip] for long press and screen readers.
class AppAddButton extends StatelessWidget {
  const AppAddButton({
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;

    return FloatingActionButton(
      tooltip: tooltip,
      backgroundColor: theme.primary,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      disabledElevation: 0,
      onPressed: onPressed,
      child: SvgIcon(UiSvgIcons.plusSign, size: 24, color: theme.onPrimary),
    );
  }
}
