import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:request_logger/controller/request_logger.dart';
import 'package:request_logger/data/request_log_filter.dart';
import 'package:request_logger/screen/request_log_list_screen.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/theme/app_radii.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/media/svg_icon.dart';
import 'package:starter_uikit/widgets/misc/app_tap_area.dart';

/// The overlay's pill: drag it anywhere inside the safe area, tap toggles the log, a badge counts failed calls.
///
/// Only the pill hit-tests, so the rest of the screen under the overlay keeps getting its touches.
class RequestLoggerDraggablePill extends StatefulWidget {
  const RequestLoggerDraggablePill({
    required this.logger,
    required this.navigatorKey,
    this.label,
    super.key,
  });

  /// Gap between the untouched pill and the right edge of the screen, clear of app-bar actions.
  static const initialRightInset = 84.0;

  /// Translucent, so the screen under the pill stays readable.
  static const opacity = 0.8;

  final RequestLogger logger;
  final GlobalKey<NavigatorState> navigatorKey;
  final String? label;

  @override
  State<RequestLoggerDraggablePill> createState() =>
      _RequestLoggerDraggablePillState();
}

class _RequestLoggerDraggablePillState
    extends State<RequestLoggerDraggablePill> {
  final _buttonKey = GlobalKey();

  /// Null keeps the pill at its top right start spot until the first drag.
  Offset? _offset;

  /// The log list this pill opened; set while it is on the navigator, so a second tap closes it.
  Route<void>? _logRoute;

  /// The keyboard covers the home indicator, so the larger of the two bounds the bottom.
  EdgeInsets get _insets {
    final padding = MediaQuery.paddingOf(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return padding.copyWith(bottom: math.max(padding.bottom, keyboard));
  }

  // A raw pointer, not a gesture, so the tap area keeps the tap and a move past the slop cancels it.
  void _drag(PointerMoveEvent event) {
    final area = _insets.deflateSize(context.size!);
    final pill = _buttonKey.currentContext!.size!;
    // From the visible spot, so a pill parked at an edge moves at once instead of after a dead zone.
    final visible = _PillLayout.place(_offset, area: area, pill: pill);

    setState(
      () => _offset = _PillLayout.clamp(
        visible + event.delta,
        area: area,
        pill: pill,
      ),
    );
  }

  void _toggleLog() {
    final open = _logRoute;

    if (open == null) {
      unawaited(_openLog());

      return;
    }

    // Details pushed from the list close with it.
    widget.navigatorKey.currentState
      ?..popUntil((route) => route == open)
      ..pop();
  }

  Future<void> _openLog() async {
    final route = MaterialPageRoute<void>(
      builder: (_) => RequestLogListScreen(logger: widget.logger),
    );
    setState(() => _logRoute = route);
    await widget.navigatorKey.currentState?.push(route);

    if (mounted) {
      setState(() => _logRoute = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomSingleChildLayout(
      delegate: _PillLayout(offset: _offset, insets: _insets),
      child: Opacity(
        opacity: RequestLoggerDraggablePill.opacity,
        child: Listener(
          onPointerMove: _drag,
          child: _PillButton(
            key: _buttonKey,
            logger: widget.logger,
            label: widget.label ?? widget.logger.strings.title,
            isLogOpen: _logRoute != null,
            onTap: _toggleLog,
          ),
        ),
      ),
    );
  }
}

/// Puts the pill at [offset] inside the area left by [insets], pulled back so all of it stays visible.
///
/// It clamps on every layout, so a rotation, a smaller window or the keyboard never pushes the pill off screen.
class _PillLayout extends SingleChildLayoutDelegate {
  const _PillLayout({required this.offset, required this.insets});

  final Offset? offset;
  final EdgeInsets insets;

  static Offset place(
    Offset? offset, {
    required Size area,
    required Size pill,
  }) => clamp(
    offset ??
        Offset(
          area.width -
              pill.width -
              RequestLoggerDraggablePill.initialRightInset,
          0,
        ),
    area: area,
    pill: pill,
  );

  /// A pill larger than the area sticks to its start.
  static Offset clamp(
    Offset offset, {
    required Size area,
    required Size pill,
  }) => Offset(
    clampDouble(offset.dx, 0, math.max(0, area.width - pill.width)),
    clampDouble(offset.dy, 0, math.max(0, area.height - pill.height)),
  );

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) =>
      insets.topLeft +
      place(offset, area: insets.deflateSize(size), pill: childSize);

  @override
  bool shouldRelayout(_PillLayout oldDelegate) =>
      offset != oldDelegate.offset || insets != oldDelegate.insets;
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.logger,
    required this.label,
    required this.isLogOpen,
    required this.onTap,
    super.key,
  });

  final RequestLogger logger;
  final String label;
  final bool isLogOpen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final strings = logger.strings;
    final action = isLogOpen ? strings.closeLog : strings.openLog;
    final failedLabel = strings.filterLabel(RequestLogFilter.failed);

    return ValueListenableBuilder(
      valueListenable: logger.store.entries,
      builder: (context, entries, face) {
        final failed = entries.where(RequestLogFilter.failed.accepts).length;

        return AppTapArea(
          onTap: onTap,
          semanticLabel: failed == 0
              ? action
              : '$action, $failedLabel: $failed',
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: kMinInteractiveDimension,
              minHeight: kMinInteractiveDimension,
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Badge.count(
                count: failed,
                isLabelVisible: failed > 0,
                backgroundColor: theme.error,
                textColor: theme.onStatus,
                child: face,
              ),
            ),
          ),
        );
      },
      child: ExcludeSemantics(
        child: _PillFace(label: label, isLogOpen: isLogOpen),
      ),
    );
  }
}

class _PillFace extends StatelessWidget {
  const _PillFace({required this.label, required this.isLogOpen});

  final String label;
  final bool isLogOpen;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final textStyles = ThemeProvider.of(context).textStyles;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.primary,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgIcon(
              isLogOpen ? UiSvgIcons.closeMark : UiSvgIcons.documentGlyph,
              size: 16,
              color: theme.onPrimary,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: textStyles.mediumBody13.copyWith(color: theme.onPrimary),
            ),
          ],
        ),
      ),
    );
  }
}
