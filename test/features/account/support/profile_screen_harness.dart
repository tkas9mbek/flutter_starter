import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:starter/core/global/storage_keys.dart';
import 'package:starter/core/preferences/data/local_settings_data_source.dart';
import 'package:starter/core/preferences/domain/settings_repository.dart';
import 'package:starter/core/preferences/ui/language/bloc/language_cubit.dart';
import 'package:starter/core/preferences/ui/theme/bloc/theme_cubit.dart';
import 'package:starter/features/account/ui/profile/bloc/user_bloc.dart';
import 'package:starter/features/account/ui/profile/screen/profile_screen.dart';
import 'package:starter/features/auth/ui/session/bloc/auth_bloc.dart';
import 'package:starter_test_support/settle.dart';

import '../../../support/pump.dart';

class MockUserBloc extends MockBloc<UserEvent, UserState> implements UserBloc {}

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

// Every bloc ProfileScreen reads: a stubbed user and auth bloc, real theme and language cubits (light, English).
class ProfileScreenHarness {
  ProfileScreenHarness(UserState userState) {
    whenListen(
      userBloc,
      const Stream<UserState>.empty(),
      initialState: userState,
    );
    whenListen(
      authBloc,
      const Stream<AuthState>.empty(),
      initialState: const AuthState.authenticated(),
    );
  }

  final userBloc = MockUserBloc();
  final authBloc = MockAuthBloc();

  // The pickers and the Why sheet open on new routes, so the blocs sit above the app.
  Future<void> pump(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      SharedPreferencesKeys.themeMode: 'light',
      SharedPreferencesKeys.languageCode: 'en',
    });
    final repository = SettingsRepository(
      LocalSettingsDataSource(await SharedPreferences.getInstance()),
    );

    // Tall, so every block is on screen and tappable without scrolling.
    tester.view
      ..physicalSize = const Size(800, 2000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<UserBloc>.value(value: userBloc),
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<ThemeCubit>(create: (_) => ThemeCubit(repository)),
          BlocProvider<LanguageCubit>(create: (_) => LanguageCubit(repository)),
        ],
        child: wrapApp(const ProfileScreen()),
      ),
    );
    // A loading user never stops the spinner, so pumpAndSettle would time out.
    await settle(tester);
  }
}
