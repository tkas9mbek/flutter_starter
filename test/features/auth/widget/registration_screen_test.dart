import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter/core/environment/model/app_environment.dart';
import 'package:starter/core/global/global_variables.dart';
import 'package:starter/features/auth/ui/register/bloc/registration_bloc.dart';
import 'package:starter/features/auth/ui/register/screen/registration_screen.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/button/app_elevated_button.dart';
import 'package:starter_uikit/widgets/status/notification_snack_bar.dart';

import '../../../support/pump.dart';

class _MockRegistrationBloc
    extends MockBloc<RegistrationEvent, RegistrationState>
    implements RegistrationBloc {}

void main() {
  late _MockRegistrationBloc bloc;

  setUp(() {
    bloc = _MockRegistrationBloc();
    getIt
      ..registerSingleton<AppEnvironment>(AppEnvironment.prod())
      ..registerFactory<RegistrationBloc>(() => bloc);
  });

  tearDown(() async {
    await getIt.unregister<AppEnvironment>();
    await getIt.unregister<RegistrationBloc>();
  });

  // The loading spinner never settles, so frames are pumped by hand.
  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      ThemeProvider(child: wrapApp(const RegistrationScreen())),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('shows the loading state on the register button', (tester) async {
    whenListen(
      bloc,
      const Stream<RegistrationState>.empty(),
      initialState: const RegistrationState.loading(),
    );

    await pumpScreen(tester);

    final button = tester.widget<AppElevatedButton>(
      find.byType(AppElevatedButton),
    );
    expect(button.loading, isTrue);
  });

  testWidgets('shows the exception snackbar on failure', (tester) async {
    whenListen(
      bloc,
      Stream.value(const RegistrationState.failure(NoInternetException())),
      initialState: const RegistrationState.initial(),
    );

    await pumpScreen(tester);

    expect(find.byType(NotificationSnackBar), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
  });
}
