import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:starter/features/auth/domain/auth_authorized_data_source.dart';
import 'package:starter/features/auth/domain/auth_local_data_source.dart';
import 'package:starter/features/auth/domain/auth_repository.dart';
import 'package:starter/features/auth/domain/auth_unauthorized_data_source.dart';
import 'package:starter/features/auth/model/auth_otp_request_body.dart';
import 'package:starter/features/auth/model/auth_token.dart';
import 'package:starter/features/auth/model/auth_verify_otp_request_body.dart';
import 'package:starter/features/auth/ui/otp/bloc/otp_bloc.dart';
import 'package:starter_test_support/dispatch_twice_while_held.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/data/repository_executor/raw_repository_executor.dart';
import 'package:starter_toolkit/data/repository_executor/repository_executor_extensions.dart';

import '../model/auth_mock_models.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockAuthorizedDataSource extends Mock
    implements AuthAuthorizedDataSource {}

class MockUnauthorizedDataSource extends Mock
    implements AuthUnauthorizedDataSource {}

class MockLocalDataSource extends Mock implements AuthLocalDataSource {}

void main() {
  late MockAuthRepository repository;

  const phone = '+79991234567';
  const otp = '1234';
  const exception = UnauthorizedException();

  setUp(() => repository = MockAuthRepository());

  test(
    'initial state is initial()',
    () => expect(OtpBloc(repository).state, const OtpState.initial()),
  );

  group('on submitted() event', () {
    const event = OtpEvent.submitted(phone: phone, otp: otp);

    blocTest<OtpBloc, OtpState>(
      'emits [loading, success] when the code is accepted',
      build: () {
        when(
          () => repository.verifyOtp(phone: phone, otp: otp),
        ).thenAnswer((_) async {});

        return OtpBloc(repository);
      },
      act: (bloc) => bloc.add(event),
      expect: () => [const OtpState.loading(), const OtpState.success()],
      verify: (_) =>
          verify(() => repository.verifyOtp(phone: phone, otp: otp)).called(1),
    );

    blocTest<OtpBloc, OtpState>(
      'emits [loading, failure] when the code is refused',
      build: () {
        when(
          () => repository.verifyOtp(phone: phone, otp: otp),
        ).thenThrow(exception);

        return OtpBloc(repository);
      },
      act: (bloc) => bloc.add(event),
      expect: () => [
        const OtpState.loading(),
        const OtpState.failure(exception),
      ],
    );
  });

  group('on resent() event', () {
    const event = OtpEvent.resent(phone: phone);

    blocTest<OtpBloc, OtpState>(
      'emits [loading, initial] once a new code is requested',
      build: () {
        when(
          () => repository.requestOtp(phone: phone),
        ).thenAnswer((_) async {});

        return OtpBloc(repository);
      },
      act: (bloc) => bloc.add(event),
      expect: () => [const OtpState.loading(), const OtpState.initial()],
      verify: (_) =>
          verify(() => repository.requestOtp(phone: phone)).called(1),
    );

    blocTest<OtpBloc, OtpState>(
      'clears a previous failure on a successful resend',
      build: () {
        when(
          () => repository.requestOtp(phone: phone),
        ).thenAnswer((_) async {});

        return OtpBloc(repository);
      },
      seed: () => const OtpState.failure(exception),
      act: (bloc) => bloc.add(event),
      expect: () => [const OtpState.loading(), const OtpState.initial()],
    );

    blocTest<OtpBloc, OtpState>(
      'emits [loading, failure] when requesting a code throws',
      build: () {
        when(
          () => repository.requestOtp(phone: phone),
        ).thenThrow(const NoInternetException());

        return OtpBloc(repository);
      },
      act: (bloc) => bloc.add(event),
      expect: () => [
        const OtpState.loading(),
        const OtpState.failure(NoInternetException()),
      ],
    );
  });

  group('double submit', () {
    late MockUnauthorizedDataSource unauthorizedDataSource;
    late MockLocalDataSource localDataSource;
    late AuthRepository authRepository;
    late Completer<AuthToken> heldVerify;
    late Completer<void> heldRequest;
    final authToken = AuthMockModels.authToken;
    const verifyBody = AuthVerifyOtpRequestBody(phone: phone, otp: otp);
    const requestBody = AuthOtpRequestBody(phone: phone);

    setUp(() {
      unauthorizedDataSource = MockUnauthorizedDataSource();
      localDataSource = MockLocalDataSource();
      authRepository = AuthRepository(
        const RawRepositoryExecutor().withErrorHandling(),
        MockAuthorizedDataSource(),
        unauthorizedDataSource,
        localDataSource,
      );
    });

    blocTest<OtpBloc, OtpState>(
      'drops a second submitted() while the first is pending',
      build: () {
        heldVerify = Completer<AuthToken>();
        when(
          () => unauthorizedDataSource.verifyOtp(verifyBody),
        ).thenAnswer((_) => heldVerify.future);
        when(
          () => localDataSource.saveToken(authToken),
        ).thenAnswer((_) async {});

        return OtpBloc(authRepository);
      },
      act: (bloc) => dispatchTwiceWhileHeld(
        bloc,
        const OtpEvent.submitted(phone: phone, otp: otp),
        () => heldVerify.complete(authToken),
      ),
      expect: () => [const OtpState.loading(), const OtpState.success()],
      verify: (_) =>
          verify(() => unauthorizedDataSource.verifyOtp(verifyBody)).called(1),
    );

    blocTest<OtpBloc, OtpState>(
      'drops a second resent() while the first is pending',
      build: () {
        heldRequest = Completer<void>();
        when(
          () => unauthorizedDataSource.requestOtp(requestBody),
        ).thenAnswer((_) => heldRequest.future);

        return OtpBloc(authRepository);
      },
      act: (bloc) => dispatchTwiceWhileHeld(
        bloc,
        const OtpEvent.resent(phone: phone),
        heldRequest.complete,
      ),
      expect: () => [const OtpState.loading(), const OtpState.initial()],
      verify: (_) => verify(
        () => unauthorizedDataSource.requestOtp(requestBody),
      ).called(1),
    );
  });
}
