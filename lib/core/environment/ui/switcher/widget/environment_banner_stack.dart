import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:request_logger/widget/request_logger_button.dart';
import 'package:starter/core/environment/model/app_environment.dart';
import 'package:starter/core/environment/ui/switcher/bloc/environment_cubit.dart';
import 'package:starter_uikit/theme/theme_provider.dart';

// Floats over the app, so a sheet or dialog barrier dims the status bar as well.
class EnvironmentBannerStack extends StatelessWidget {
  const EnvironmentBannerStack({
    required this.child,
    required this.navigatorKey,
    super.key,
  });

  final Widget child;
  final GlobalKey<NavigatorState> navigatorKey;

  // Room a top-of-screen strip leaves below the status bar so the pill does not cover its text.
  static double clearanceOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PillClearance>()?.height ?? 0;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EnvironmentCubit, AppEnvironment>(
      builder: (context, env) => Stack(
        children: [
          Positioned.fill(
            key: const ValueKey('app-content'),
            child: _PillClearance(
              height: env.showBanner ? _FloatingBanner.overhang : 0,
              child: child,
            ),
          ),
          if (env.showBanner) ...[
            _FloatingBanner(env: env, navigatorKey: navigatorKey),
          ],
        ],
      ),
    );
  }
}

class _PillClearance extends InheritedWidget {
  const _PillClearance({required this.height, required super.child});

  final double height;

  @override
  bool updateShouldNotify(_PillClearance oldWidget) =>
      height != oldWidget.height;
}

class _FloatingBanner extends StatelessWidget {
  const _FloatingBanner({required this.env, required this.navigatorKey});

  // How far the pill rises into the status bar, so it stays above app-bar titles.
  static const _rise = 13.0;

  // How far the pill reaches below the status bar, with a little air.
  static const overhang = 14.0;

  final AppEnvironment env;
  final GlobalKey<NavigatorState> navigatorKey;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final statusBar = MediaQuery.paddingOf(context).top;

    return Positioned(
      top: max(statusBar - _rise, 0),
      left: 0,
      right: 0,
      child: Center(
        child: Material(
          type: MaterialType.transparency,
          child: MediaQuery.withNoTextScaling(
            child: RequestLoggerButton(
              label: env.name,
              color: env.useMock ? theme.info : theme.warning,
              navigatorKey: navigatorKey,
            ),
          ),
        ),
      ),
    );
  }
}
