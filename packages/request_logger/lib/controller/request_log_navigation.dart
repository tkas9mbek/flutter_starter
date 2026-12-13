import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:request_logger/controller/request_logger.dart';
import 'package:request_logger/screen/request_log_list_screen.dart';

/// Opens and closes one logger's list, so every pill of that logger closes what another one opened.
final class RequestLogNavigation {
  RequestLogNavigation(this._logger);

  final RequestLogger _logger;
  final _isOpen = ValueNotifier(false);

  _RequestLogRoute? _route;

  /// True while the list opened here is on a navigator; pills show it as a close action.
  ValueListenable<bool> get isOpen => _isOpen;

  /// Closes the open list, or pushes one on the navigator of [navigatorKey].
  void toggle(GlobalKey<NavigatorState> navigatorKey) {
    if (_route != null) {
      return close();
    }

    if (navigatorKey.currentState case final navigator?) {
      unawaited(open(navigator));
    }
  }

  /// Pushes the list on [navigator]; when it is already open, pops the screens above it instead.
  Future<void> open(NavigatorState navigator) async {
    if (_route case final route? when route.isActive) {
      return route.navigator?.popUntil((top) => top == route);
    }

    final route = _RequestLogRoute(
      builder: (_) => RequestLogListScreen(logger: _logger),
      onDisposed: _forget,
    );
    _route = route;
    _isOpen.value = true;
    await navigator.push(route);
    _forget(route);
  }

  /// Pops the list and every screen pushed above it, details and host sheets alike.
  void close() {
    final route = _route;

    if (route == null) {
      return;
    }

    if (!route.isActive) {
      return _forget(route);
    }

    route.navigator
      ?..popUntil((top) => top == route)
      ..pop();
  }

  void _forget(Route<void> route) {
    if (_route != route) {
      return;
    }

    _route = null;
    _isOpen.value = false;
  }
}

// Reports its disposal, which is the only signal left when its whole navigator is torn down.
class _RequestLogRoute extends MaterialPageRoute<void> {
  _RequestLogRoute({required super.builder, required this.onDisposed});

  final ValueChanged<Route<void>> onDisposed;

  @override
  void dispose() {
    // A torn-down navigator disposes routes while the tree is locked, so listeners hear of it a microtask later.
    scheduleMicrotask(() => onDisposed(this));
    super.dispose();
  }
}
