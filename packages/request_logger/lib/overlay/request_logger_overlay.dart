import 'package:flutter/widgets.dart';
import 'package:request_logger/controller/request_logger.dart';
import 'package:request_logger/overlay/request_logger_draggable_pill.dart';

/// One draggable log pill above every route of the app, from [show] until [dismiss] or the app restarts.
final class RequestLoggerOverlay {
  RequestLoggerOverlay(this._logger);

  final RequestLogger _logger;

  OverlayEntry? _entry;
  OverlayState? _host;

  /// False again once the overlay holding the pill is gone, so a rebuilt app can show it anew.
  bool get isShown => _host?.mounted ?? false;

  /// Puts the pill in the root overlay of [context]; does nothing while it is already shown.
  ///
  /// The overlay sits outside any route, so the log is pushed through [navigatorKey]. [label] defaults to
  /// the log title.
  void show(
    BuildContext context, {
    required GlobalKey<NavigatorState> navigatorKey,
    String? label,
  }) {
    if (isShown) {
      return;
    }

    _remove();
    final host = Overlay.of(context, rootOverlay: true);
    final entry = OverlayEntry(
      builder: (_) => RequestLoggerDraggablePill(
        logger: _logger,
        navigatorKey: navigatorKey,
        label: label,
      ),
    );
    _entry = entry;
    _host = host;
    host.insert(entry);
  }

  void dismiss() => _remove();

  /// Also drops an entry left in an overlay that is gone, so a later [show] starts clean.
  void _remove() {
    _entry
      ?..remove()
      ..dispose();
    _entry = null;
    _host = null;
  }
}
