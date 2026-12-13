import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:starter/core/environment/data/local_environment_data_source.dart';
import 'package:starter/core/environment/domain/environment_data_source.dart';
import 'package:starter/core/environment/domain/environment_repository.dart';
import 'package:starter/core/environment/model/app_environment.dart';
import 'package:starter/core/environment/ui/switcher/bloc/environment_cubit.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

// Writes throw; reads succeed, so EnvironmentCubit, which reads in its initializer, can still be built.
class _ThrowingEnvironmentDataSource implements EnvironmentDataSource {
  @override
  String? getEnvName() => null;

  @override
  Future<void> saveEnvName(String name) async =>
      throw const DevelopmentException();

  @override
  Future<void> clearSecureStorage() async => throw const DevelopmentException();
}

// Cubit → EnvironmentRepository → LocalEnvironmentDataSource → in-memory SharedPreferences; secure storage mocked.
void main() {
  // The template's dev() and prod() still point at example.com, which a switch refuses.
  const devEnvironment = AppEnvironment(
    name: 'dev',
    baseApiUrl: 'https://dev.api.test/api',
    baseUrl: 'https://dev.api.test',
    showBanner: true,
    useMock: false,
  );
  const prodEnvironment = AppEnvironment(
    name: 'prod',
    baseApiUrl: 'https://api.test/api',
    baseUrl: 'https://api.test',
    showBanner: false,
    useMock: false,
  );

  late EnvironmentDataSource environmentDataSource;
  late EnvironmentRepository environmentRepository;
  late SharedPreferences sharedPreferences;
  late MockFlutterSecureStorage mockSecureStorage;
  OnEnvironmentChanged? onEnvironmentChanged;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    sharedPreferences = await SharedPreferences.getInstance();
    mockSecureStorage = MockFlutterSecureStorage();

    when(() => mockSecureStorage.deleteAll()).thenAnswer((_) async {});

    environmentDataSource = LocalEnvironmentDataSource(
      sharedPreferences,
      mockSecureStorage,
    );
    environmentRepository = EnvironmentRepository(
      environmentDataSource,
      onEnvironmentChanged,
    );
  });

  group('EnvironmentCubit integration', () {
    late EnvironmentCubit environmentCubit;

    setUp(() => environmentCubit = EnvironmentCubit(environmentRepository));

    test(
      'initial state defaults to Mock when no saved preference',
      () => expect(environmentCubit.state, AppEnvironment.mock()),
    );

    blocTest<EnvironmentCubit, AppEnvironment>(
      'completes full flow: Cubit → Repository → DataSource → SharedPreferences (Dev)',
      build: () => environmentCubit,
      act: (cubit) => cubit.setEnvironment(devEnvironment),
      expect: () => [devEnvironment],
      verify: (_) {
        expect(sharedPreferences.getString('env_url_key'), 'dev');
        verify(() => mockSecureStorage.deleteAll()).called(1);
      },
    );

    blocTest<EnvironmentCubit, AppEnvironment>(
      'does nothing when selecting the current environment',
      build: () => environmentCubit,
      act: (cubit) => cubit.setEnvironment(AppEnvironment.mock()),
      expect: () => <AppEnvironment>[],
      verify: (_) {
        final savedEnv = sharedPreferences.getString('env_url_key');
        expect(savedEnv, isNull);
        verifyNever(() => mockSecureStorage.deleteAll());
      },
    );

    blocTest<EnvironmentCubit, AppEnvironment>(
      'completes full flow: Cubit → Repository → DataSource → SharedPreferences (Production)',
      build: () => environmentCubit,
      act: (cubit) => cubit.setEnvironment(prodEnvironment),
      expect: () => [prodEnvironment],
      verify: (_) => expect(sharedPreferences.getString('env_url_key'), 'prod'),
    );

    test('loads saved environment preference from SharedPreferences', () async {
      await sharedPreferences.setString('env_url_key', 'dev');

      final cubit = EnvironmentCubit(environmentRepository);

      expect(cubit.state, AppEnvironment.dev());
    });

    test('falls back to Mock when the stored name is unrecognised', () async {
      await sharedPreferences.setString('env_url_key', 'unknown');

      final cubit = EnvironmentCubit(environmentRepository);

      expect(cubit.state, AppEnvironment.mock());
    });

    blocTest<EnvironmentCubit, AppEnvironment>(
      'switches between environments multiple times',
      build: () => environmentCubit,
      act: (cubit) async {
        await cubit.setEnvironment(devEnvironment);
        await cubit.setEnvironment(prodEnvironment);
        await cubit.setEnvironment(AppEnvironment.mock());
      },
      expect: () => [devEnvironment, prodEnvironment, AppEnvironment.mock()],
      verify: (_) {
        final savedEnv = sharedPreferences.getString('env_url_key');
        expect(savedEnv, 'mock'); // Last value
      },
    );
  });

  group('EnvironmentCubit with onEnvironmentChanged callback', () {
    late EnvironmentCubit environmentCubit;
    var callbackInvoked = false;
    AppEnvironment? callbackEnvironment;

    setUp(() {
      callbackInvoked = false;
      callbackEnvironment = null;

      environmentRepository = EnvironmentRepository(environmentDataSource, (
        env,
      ) async {
        callbackInvoked = true;
        callbackEnvironment = env;
      });
      environmentCubit = EnvironmentCubit(environmentRepository);
    });

    blocTest<EnvironmentCubit, AppEnvironment>(
      'invokes callback when environment changes',
      build: () => environmentCubit,
      act: (cubit) => cubit.setEnvironment(devEnvironment),
      expect: () => [devEnvironment],
      verify: (_) {
        expect(callbackInvoked, isTrue);
        expect(callbackEnvironment, devEnvironment);
      },
    );

    blocTest<EnvironmentCubit, AppEnvironment>(
      'invokes callback for each environment change',
      build: () => environmentCubit,
      act: (cubit) async {
        await cubit.setEnvironment(prodEnvironment);
        await cubit.setEnvironment(AppEnvironment.mock());
      },
      expect: () => [prodEnvironment, AppEnvironment.mock()],
      verify: (_) {
        expect(callbackInvoked, isTrue);
        expect(callbackEnvironment, AppEnvironment.mock()); // Last value
      },
    );
  });

  group('EnvironmentCubit failure branch', () {
    late EnvironmentCubit environmentCubit;
    var callbackInvoked = false;

    setUp(() {
      callbackInvoked = false;
      environmentCubit = EnvironmentCubit(
        EnvironmentRepository(
          _ThrowingEnvironmentDataSource(),
          (_) async => callbackInvoked = true,
        ),
      );
    });

    test(
      'surfaces a data-source failure end-to-end',
      () => expectLater(
        environmentCubit.setEnvironment(devEnvironment),
        throwsA(isA<DevelopmentException>()),
      ),
    );

    test(
      'does not emit or notify when persisting the environment fails',
      () async {
        await expectLater(
          environmentCubit.setEnvironment(devEnvironment),
          throwsA(isA<DevelopmentException>()),
        );

        expect(environmentCubit.state, AppEnvironment.mock());
        expect(callbackInvoked, isFalse);
      },
    );
  });

  group('placeholder hosts', () {
    var callbackInvoked = false;

    setUp(() {
      callbackInvoked = false;
      environmentRepository = EnvironmentRepository(
        environmentDataSource,
        (_) async => callbackInvoked = true,
      );
    });

    for (final environment in [AppEnvironment.dev(), AppEnvironment.prod()]) {
      test(
        'refuses ${environment.name} before persisting or reconfiguring',
        () async {
          final cubit = EnvironmentCubit(environmentRepository);

          await expectLater(
            cubit.setEnvironment(environment),
            throwsA(isA<DevelopmentException>()),
          );

          expect(cubit.state, AppEnvironment.mock());
          expect(sharedPreferences.getString('env_url_key'), isNull);
          verifyNever(() => mockSecureStorage.deleteAll());
          expect(callbackInvoked, isFalse);
        },
      );
    }
  });
}
