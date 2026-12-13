import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:starter/features/auth/domain/auth_authorized_data_source.dart';
import 'package:starter/features/auth/domain/auth_local_data_source.dart';
import 'package:starter/features/auth/domain/auth_repository.dart';
import 'package:starter/features/auth/domain/auth_unauthorized_data_source.dart';
import 'package:starter/features/auth/model/auth_login_request_body.dart';
import 'package:starter/features/auth/model/auth_token.dart';
import 'package:starter/features/auth/ui/session/bloc/auth_bloc.dart';
import 'package:starter_test_support/dispatch_twice_while_held.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/data/repository_executor/raw_repository_executor.dart';
import 'package:starter_toolkit/data/repository_executor/repository_executor_extensions.dart';

import '../model/auth_mock_models.dart';

class MockAuthorizedDataSource extends Mock
    implements AuthAuthorizedDataSource {}

class MockUnauthorizedDataSource extends Mock
    implements AuthUnauthorizedDataSource {}

class MockLocalDataSource extends Mock implements AuthLocalDataSource {}

void main() {
  setUpAll(() {
    registerFallbackValue(const AuthLoginRequestBody(phone: '', password: ''));
    registerFallbackValue(AuthMockModels.authToken);
  });

  late AuthBloc authBloc;
  late MockAuthorizedDataSource authorizedDataSource;
  late MockUnauthorizedDataSource unauthorizedDataSource;
  late MockLocalDataSource localDataSource;
  late AuthRepository authRepository;

  setUp(() {
    authorizedDataSource = MockAuthorizedDataSource();
    unauthorizedDataSource = MockUnauthorizedDataSource();
    localDataSource = MockLocalDataSource();
    authRepository = AuthRepository(
      const RawRepositoryExecutor().withErrorHandling(),
      authorizedDataSource,
      unauthorizedDataSource,
      localDataSource,
    );
    authBloc = AuthBloc(authRepository);
  });

  test(
    'initial state is unknown()',
    () => expect(authBloc.state, const AuthState.unknown()),
  );

  group('on initialized() event', () {
    const event = AuthEvent.initialized();

    blocTest<AuthBloc, AuthState>(
      'emits [loading, authenticated] when hasToken is true.',
      build: () {
        when(
          () => localDataSource.clearIfNotLaunchedBefore(),
        ).thenAnswer((_) async => true);
        when(
          () => localDataSource.getToken(),
        ).thenAnswer((_) async => AuthMockModels.authToken);

        return authBloc;
      },
      act: (bloc) => bloc.add(event),
      expect: () => [const AuthState.authenticated()],
      verify: (_) {
        verify(() => localDataSource.clearIfNotLaunchedBefore()).called(1);
        verify(() => localDataSource.getToken()).called(1);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'emits [loading, unauthenticated] when hasToken is false.',
      build: () {
        when(
          () => localDataSource.clearIfNotLaunchedBefore(),
        ).thenAnswer((_) async => true);
        when(() => localDataSource.getToken()).thenAnswer((_) async => null);

        return authBloc;
      },
      act: (bloc) => bloc.add(event),
      expect: () => [const AuthState.unauthenticated()],
      verify: (_) {
        verify(() => localDataSource.clearIfNotLaunchedBefore()).called(1);
        verify(() => localDataSource.getToken()).called(1);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'emits [newUser] on first launch without checking for a token.',
      build: () {
        when(
          () => localDataSource.clearIfNotLaunchedBefore(),
        ).thenAnswer((_) async => false);

        return authBloc;
      },
      act: (bloc) => bloc.add(event),
      expect: () => [const AuthState.newUser()],
      verify: (_) => verifyNever(() => localDataSource.getToken()),
    );

    blocTest<AuthBloc, AuthState>(
      'emits [unauthenticated] when the token check throws an AppException.',
      build: () {
        when(
          () => localDataSource.clearIfNotLaunchedBefore(),
        ).thenAnswer((_) async => true);
        when(
          () => localDataSource.getToken(),
        ).thenThrow(const DevelopmentException());

        return authBloc;
      },
      act: (bloc) => bloc.add(event),
      expect: () => [const AuthState.unauthenticated()],
      verify: (_) {
        verify(() => localDataSource.clearIfNotLaunchedBefore()).called(1);
        verify(() => localDataSource.getToken()).called(1);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'propagates raw (non-AppException) errors instead of swallowing them.',
      build: () {
        when(
          () => localDataSource.clearIfNotLaunchedBefore(),
        ).thenAnswer((_) async => true);
        when(() => localDataSource.getToken()).thenThrow(Exception('Error'));

        // Built here so bloc_test's observer is in place before AuthBloc captures it; else `errors:` sees nothing.
        return AuthBloc(authRepository);
      },
      act: (bloc) async {
        bloc.add(event);
        await pumpEventQueue();
      },
      expect: () => <AuthState>[],
      errors: () => [isA<Exception>()],
    );
  });

  group('on logoutRequested() event', () {
    const event = AuthEvent.logoutRequested();

    blocTest<AuthBloc, AuthState>(
      'calls logout on AuthRepository.',
      build: () {
        when(
          () => localDataSource.getToken(),
        ).thenAnswer((_) async => AuthMockModels.authToken);
        when(() => localDataSource.clearStorage()).thenAnswer((_) async {});
        when(() => authorizedDataSource.logout(any())).thenAnswer((_) async {});

        return authBloc;
      },
      act: (bloc) => bloc.add(event),
      expect: () => [const AuthState.unauthenticated()],
      verify: (_) {
        verify(() => localDataSource.clearStorage()).called(1);
        verify(
          () => authorizedDataSource.logout(AuthMockModels.authToken),
        ).called(1);
      },
    );

    late Completer<AuthToken?> heldToken;

    blocTest<AuthBloc, AuthState>(
      'drops a second logoutRequested() while the first is pending',
      build: () {
        heldToken = Completer<AuthToken?>();
        when(
          () => localDataSource.getToken(),
        ).thenAnswer((_) => heldToken.future);
        when(() => localDataSource.clearStorage()).thenAnswer((_) async {});
        when(() => authorizedDataSource.logout(any())).thenAnswer((_) async {});

        return authBloc;
      },
      act: (bloc) => dispatchTwiceWhileHeld(
        bloc,
        event,
        () => heldToken.complete(AuthMockModels.authToken),
      ),
      expect: () => [const AuthState.unauthenticated()],
      verify: (_) {
        verify(() => localDataSource.getToken()).called(1);
        verify(() => authorizedDataSource.logout(any())).called(1);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'stays signed out when the token read fails',
      build: () {
        when(
          () => localDataSource.getToken(),
        ).thenThrow(const DevelopmentException());
        when(() => localDataSource.clearStorage()).thenAnswer((_) async {});

        // Built here so bloc_test's observer is in place before AuthBloc captures it.
        return AuthBloc(authRepository);
      },
      act: (bloc) async {
        bloc.add(event);
        await pumpEventQueue();
      },
      expect: () => [const AuthState.unauthenticated()],
      errors: () => <Object>[],
      verify: (_) {
        verify(() => localDataSource.clearStorage()).called(1);
        verifyNever(() => authorizedDataSource.logout(any()));
      },
    );

    blocTest<AuthBloc, AuthState>(
      'stays signed out when clearing storage fails',
      build: () {
        when(() => localDataSource.getToken()).thenAnswer((_) async => null);
        when(
          () => localDataSource.clearStorage(),
        ).thenThrow(const DevelopmentException());

        return AuthBloc(authRepository);
      },
      act: (bloc) async {
        bloc.add(event);
        await pumpEventQueue();
      },
      expect: () => [const AuthState.unauthenticated()],
      errors: () => <Object>[],
    );
  });

  group('on repository status changes', () {
    // A failed token refresh calls AuthRepository.logout() directly; the bloc must follow without logoutRequested().
    blocTest<AuthBloc, AuthState>(
      'emits [unauthenticated] when the repository signs out with no token left.',
      build: () {
        when(() => localDataSource.getToken()).thenAnswer((_) async => null);
        when(() => localDataSource.clearStorage()).thenAnswer((_) async {});

        return authBloc;
      },
      act: (_) => authRepository.logout(),
      expect: () => [const AuthState.unauthenticated()],
      verify: (_) {
        verify(() => localDataSource.clearStorage()).called(1);
        verifyNever(() => authorizedDataSource.logout(any()));
      },
    );

    blocTest<AuthBloc, AuthState>(
      'emits [authenticated] when the repository signs in.',
      build: () {
        when(
          () => unauthorizedDataSource.login(any()),
        ).thenAnswer((_) async => AuthMockModels.authToken);
        when(
          () => localDataSource.saveToken(AuthMockModels.authToken),
        ).thenAnswer((_) async {});

        return authBloc;
      },
      act: (_) => authRepository.login(phone: '+79991234567', password: 'pw'),
      expect: () => [const AuthState.authenticated()],
    );
  });

  group('on loggedOut() event', () {
    const event = AuthEvent.loggedOut();

    blocTest<AuthBloc, AuthState>(
      'emits [unauthenticated] state.',
      build: () => authBloc,
      act: (bloc) => bloc.add(event),
      expect: () => [const AuthState.unauthenticated()],
    );
  });

  group('on signedIn() event', () {
    const event = AuthEvent.signedIn();

    blocTest<AuthBloc, AuthState>(
      'emits [authenticated] state.',
      build: () => authBloc,
      act: (bloc) => bloc.add(event),
      expect: () => [const AuthState.authenticated()],
    );
  });
}
