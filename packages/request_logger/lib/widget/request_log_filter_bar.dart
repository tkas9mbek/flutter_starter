import 'package:flutter/material.dart';
import 'package:request_logger/data/request_log_filter.dart';
import 'package:request_logger/strings/request_logger_strings.dart';
import 'package:request_logger/widget/request_log_filter_chip.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/form/controller_text_field.dart';
import 'package:starter_uikit/widgets/media/svg_icon.dart';

/// The search field over URL, method and code, then one chip per status filter, scrolling sideways when narrow.
class RequestLogFilterBar extends StatelessWidget {
  const RequestLogFilterBar({
    required this.search,
    required this.filter,
    required this.strings,
    required this.onFilterChanged,
    super.key,
  });

  final TextEditingController search;
  final RequestLogFilter filter;
  final RequestLoggerStrings strings;
  final ValueChanged<RequestLogFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: ControllerTextField(
            controller: search,
            hint: strings.searchHint,
            hasClearButton: true,
            textInputAction: TextInputAction.search,
            prefixIcon: SvgIcon(
              UiSvgIcons.searchGlyph,
              size: 20,
              color: theme.textTertiary,
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            spacing: 8,
            children: [
              for (final value in RequestLogFilter.values) ...[
                RequestLogFilterChip(
                  label: strings.filterLabel(value),
                  isSelected: value == filter,
                  onTap: () => onFilterChanged(value),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
