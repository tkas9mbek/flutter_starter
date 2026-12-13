import 'package:flutter/material.dart';
import 'package:starter_uikit/theme/app_radii.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/misc/app_tap_area.dart';

/// One status filter tab of the request list; the selected one is outlined in the accent colour.
class RequestLogFilterChip extends StatelessWidget {
  const RequestLogFilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final textStyles = ThemeProvider.of(context).textStyles;
    final borderRadius = BorderRadius.circular(AppRadii.sm);

    return ClipRRect(
      borderRadius: borderRadius,
      child: AppTapArea(
        onTap: onTap,
        selected: isSelected,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isSelected ? theme.selectedSurface : theme.surface,
            borderRadius: borderRadius,
            border: Border.all(color: isSelected ? theme.accent : theme.border),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Text(
              label,
              style: textStyles.mediumBody13.copyWith(
                color: isSelected ? theme.accent : theme.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
