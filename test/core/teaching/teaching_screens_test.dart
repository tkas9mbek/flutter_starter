import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter/core/global/global_variables.dart';
import 'package:starter/core/teaching/model/teaching_catalog.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/ui/sheet/widget/teaching_sheet.dart';
import 'package:starter/features/application/environment/model/app_environment.dart';
import 'package:starter/features/application/global/bloc/auth_bloc.dart';
import 'package:starter/features/application/root/widget/user_provider.dart';
import 'package:starter/features/profile/ui/overview/screen/profile_screen.dart';
import 'package:starter_uikit/theme/theme_provider.dart';

import '../../features/profile/model/profile_mock_models.dart';
import '../../support/pump.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

const _whyTooltip = 'Why is this built this way?';

void main() {
  late _MockAuthBloc authBloc;

  Future<void> useEnvironment(AppEnvironment environment) async {
    if (getIt.isRegistered<AppEnvironment>()) {
      await getIt.unregister<AppEnvironment>();
    }

    getIt.registerSingleton<AppEnvironment>(environment);
  }

  setUp(() {
    authBloc = _MockAuthBloc();
    whenListen(
      authBloc,
      const Stream<AuthState>.empty(),
      initialState: const AuthState.authenticated(),
    );
  });

  tearDown(() => getIt.unregister<AppEnvironment>());

  // The sheet is a modal route, so the theme and the auth bloc sit above the app.
  Future<void> pumpProfile(WidgetTester tester) => tester.pumpTall(
    ThemeProvider(
      child: BlocProvider<AuthBloc>.value(
        value: authBloc,
        child: wrapApp(
          UserProvider(
            user: ProfileMockModels.user,
            child: const ProfileScreen(),
          ),
        ),
      ),
    ),
  );

  group('ProfileScreen Why button', () {
    for (final (environment, matcher) in [
      (AppEnvironment.prod(), findsNothing),
      (AppEnvironment.mock(), findsOneWidget),
    ]) {
      testWidgets('in ${environment.name}', (tester) async {
        await useEnvironment(environment);
        await pumpProfile(tester);

        expect(find.byTooltip(_whyTooltip), matcher);
      });
    }

    testWidgets('opens the profile teachings', (tester) async {
      await useEnvironment(AppEnvironment.mock());
      await pumpProfile(tester);

      await tester.tap(find.byTooltip(_whyTooltip));
      await tester.pumpAndSettle();

      expect(find.byType(TeachingSheet), findsOneWidget);
      for (final teaching in TeachingCatalog.forScreen(
        TeachingScreen.profile,
      )) {
        expect(find.text(teaching.pattern), findsOneWidget);
      }
    });
  });
}
