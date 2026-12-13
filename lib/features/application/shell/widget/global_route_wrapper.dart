import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nested/nested.dart';
import 'package:starter/core/router/app_router.dart';
import 'package:starter/features/auth/ui/session/bloc/auth_bloc.dart';

// Owns where the session puts the user: the first route on launch, then every status change.
class GlobalRouteWrapper extends SingleChildStatelessWidget {
  const GlobalRouteWrapper({required this.router, super.key, super.child});

  // A stuck storage read must not leave the user on the splash for good.
  static const _sessionTimeout = Duration(seconds: 5);

  final AppRouter router;

  // The native splash stays (main defers the first frame) until this route is on screen, so login never flashes.
  static Future<DeepLink> resolveLaunchLink(
    BuildContext context, {
    required PlatformDeepLink link,
    required AppRouter router,
  }) async {
    if (router.hasEntries) {
      return link;
    }

    final routes = await launchRoutes(context.read<AuthBloc>());
    final binding = WidgetsBinding.instance;
    binding
      ..addPostFrameCallback((_) => binding.allowFirstFrame())
      ..scheduleFrame();

    return DeepLink(routes);
  }

  @visibleForTesting
  static Future<List<PageRouteInfo>> launchRoutes(AuthBloc authBloc) async {
    final current = authBloc.state;
    final state = current is UnknownAuthState
        ? await authBloc.stream
              .firstWhere((state) => state is! UnknownAuthState)
              .timeout(
                _sessionTimeout,
                onTimeout: () => const AuthState.unauthenticated(),
              )
        : current;

    return [_routeFor(state)];
  }

  // New users land on login too; point this at an onboarding route when the project adds one.
  static PageRouteInfo _routeFor(AuthState state) =>
      state is AuthenticatedAuthState
      ? const AuthenticatedRouter()
      : const LoginRoute();

  @override
  Widget buildWithChild(BuildContext context, Widget? child) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        // resolveLaunchLink places the first route; this only moves a stack that already exists.
        if (router.hasEntries && state is! UnknownAuthState) {
          unawaited(router.replaceAll([_routeFor(state)]));
        }
      },
      child: child,
    );
  }
}
