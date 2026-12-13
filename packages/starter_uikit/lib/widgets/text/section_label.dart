import 'package:flutter/material.dart';
import 'package:starter_uikit/theme/theme_provider.dart';

/// Secondary-colored label above a grouped card or list section.
/// [padding] defaults to the card inset plus the gap to the card below.
class SectionLabel extends StatelessWidget {
  const SectionLabel(
    this.text, {
    this.padding = const EdgeInsets.fromLTRB(16, 0, 16, 8),
    super.key,
  });

  final String text;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final textStyles = ThemeProvider.of(context).textStyles;

    return Padding(
      padding: padding,
      child: Text(
        text,
        style: textStyles.mediumBody13.copyWith(color: theme.textSecondary),
      ),
    );
  }
}
