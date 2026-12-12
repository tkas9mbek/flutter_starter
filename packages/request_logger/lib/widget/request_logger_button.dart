import 'package:flutter/material.dart';
import 'package:request_logger/controller/request_logger.dart';
import 'package:request_logger/screen/request_log_list_screen.dart';
import 'package:starter_uikit/theme/app_radii.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/misc/app_tap_area.dart';

/// Compact flat pill, filled with [color] (a status token, `theme.warning` by
/// default), that opens the captured HTTP request log list.
///
/// Renders outside the app's routed content (it shares a [Stack] with it,
/// not a subtree), so it has no Navigator ancestor of its own — it pushes
/// through [navigatorKey] instead of `Navigator.of(context)`.
class RequestLoggerButton extends StatelessWidget {
  const RequestLoggerButton({
    required this.label,
    required this.navigatorKey,
    this.color,
    this.logger,
    super.key,
  });

  final String label;
  final GlobalKey<NavigatorState> navigatorKey;
  final Color? color;

  /// Defaults to the one behind [RequestLogger.dioInterceptor].
  final RequestLogger? logger;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final textStyles = ThemeProvider.of(context).textStyles;
    final borderRadius = BorderRadius.circular(AppRadii.sm);
    final strings = (logger ?? RequestLogger.instance).strings;

    return ClipRRect(
      borderRadius: borderRadius,
      child: AppTapArea(
        onTap: _openLogList,
        semanticLabel: strings.openLog,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color ?? theme.warning,
            borderRadius: borderRadius,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: textStyles.mediumBody13.copyWith(
                    color: theme.onStatus,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.bug_report_outlined,
                  size: 14,
                  color: theme.onStatus,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openLogList() => navigatorKey.currentState?.push(
    MaterialPageRoute<void>(
      builder: (_) => RequestLogListScreen(logger: logger),
    ),
  );
}
