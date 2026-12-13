import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:starter/core/router/app_router.dart';
import 'package:starter/features/application/shell/widget/global_route_wrapper.dart';
import 'package:starter/features/auth/ui/session/bloc/auth_bloc.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

class _MockRouter extends Mock implements AppRouter {}

void main() {
  late _MockAuthBloc authBloc;
  late StreamController<AuthState> states;

  setUp(() {
    authBloc = _MockAuthBloc();
    states = StreamController<AuthState>.broadcast();
    addTearDown(states.close);
    whenListen(
      authBloc,
      states.stream,
      initialState: const AuthState.unknown(),
    );
  });

  List<String> names(List<PageRouteInfo> routes) => [
    for (final route in routes) ...[route.routeName],
  ];

  group('the first route', () {
    test('waits for the session, then opens the tabs when signed in', () async {
      var resolved = false;
      final routes = GlobalRouteWrapper.launchRoutes(authBloc);
      unawaited(routes.whenComplete(() => resolved = true));

      await pumpEventQueue();
      expect(resolved, isFalse);

      states.add(const AuthState.authenticated());

      expect(names(await routes), [AuthenticatedRouter.name]);
    });

    test('opens login for a signed-out or a new user', () async {
      for (final state in const [
        AuthState.unauthenticated(),
        AuthState.newUser(),
      ]) {
        final routes = GlobalRouteWrapper.launchRoutes(authBloc);
        states.add(state);

        expect(names(await routes), [LoginRoute.name]);
      }
    });

    testWidgets('falls back to login when the session never resolves', (
      tester,
    ) async {
      List<PageRouteInfo>? routes;
      unawaited(
        GlobalRouteWrapper.launchRoutes(
          authBloc,
        ).then((value) => routes = value),
      );

      await tester.pump(const Duration(seconds: 5));

      expect(names(routes!), [LoginRoute.name]);
    });
  });

  group('GlobalRouteWrapper', () {
    late _MockRouter router;

    setUp(() {
      router = _MockRouter();
      when(() => router.replaceAll(any())).thenAnswer((_) async {});
    });

    setUpAll(() => registerFallbackValue(<PageRouteInfo>[]));

    Future<void> pumpWrapper(WidgetTester tester) => tester.pumpWidget(
      BlocProvider<AuthBloc>.value(
        value: authBloc,
        child: GlobalRouteWrapper(router: router, child: const SizedBox()),
      ),
    );

    testWidgets('leaves the first route to the router delegate', (
      tester,
    ) async {
      when(() => router.hasEntries).thenReturn(false);
      await pumpWrapper(tester);

      states.add(const AuthState.authenticated());
      await tester.pump();

      verifyNever(() => router.replaceAll(any()));
    });

    testWidgets('moves an existing stack when the session changes', (
      tester,
    ) async {
      when(() => router.hasEntries).thenReturn(true);
      await pumpWrapper(tester);

      states.add(const AuthState.unauthenticated());
      await tester.pump();

      verify(() => router.replaceAll(any())).called(1);
    });
  });
}
