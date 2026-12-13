import 'package:flutter/material.dart';
import 'package:request_logger/controller/request_logger.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/theme/app_radii.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/media/svg_icon.dart';
import 'package:starter_uikit/widgets/misc/app_tap_area.dart';

/// Compact flat pill, filled with [color] (`theme.warning` by default), that toggles the request log.
/// It shares the open log with the overlay pill, so either one closes it.
/// It sits beside the routed content with no Navigator above it, so it pushes through [navigatorKey].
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
    final resolvedLogger = logger ?? RequestLogger.instance;
    final strings = resolvedLogger.strings;
    final navigation = resolvedLogger.navigation;

    return ValueListenableBuilder(
      valueListenable: navigation.isOpen,
      builder: (context, isLogOpen, _) => ClipRRect(
        borderRadius: borderRadius,
        child: AppTapArea(
          onTap: () => navigation.toggle(navigatorKey),
          semanticLabel: isLogOpen ? strings.closeLog : strings.openLog,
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
                  SvgIcon(
                    isLogOpen ? UiSvgIcons.closeMark : UiSvgIcons.documentGlyph,
                    size: 14,
                    color: theme.onStatus,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
