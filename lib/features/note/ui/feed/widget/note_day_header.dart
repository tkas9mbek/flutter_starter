import 'package:flutter/material.dart';
import 'package:starter_toolkit/utils/date/date_time_functions.dart';
import 'package:starter_uikit/theme/theme_provider.dart';

// "Today", "Yesterday" or the date, above the first note of that day.
class NoteDayHeader extends StatelessWidget {
  const NoteDayHeader({required this.day, super.key});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final textStyles = ThemeProvider.of(context).textStyles;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        getLocalizedDateLabel(context, day),
        style: textStyles.mediumBody13.copyWith(color: theme.textSecondary),
      ),
    );
  }
}
