import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:starter/core/environment/model/app_environment.dart';
import 'package:starter/core/global/global_variables.dart';
import 'package:starter/features/auth/ui/otp/bloc/otp_bloc.dart';
import 'package:starter/features/auth/ui/otp/screen/otp_screen.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_uikit/l10n/generated/l10n.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/button/app_elevated_button.dart';

import '../../../support/pump.dart';

class _MockOtpBloc extends MockBloc<OtpEvent, OtpState> implements OtpBloc {}

void main() {
  late _MockOtpBloc bloc;

  setUp(() {
    bloc = _MockOtpBloc();
    getIt
      ..registerSingleton<AppEnvironment>(AppEnvironment.prod())
      ..registerFactory<OtpBloc>(() => bloc);
  });

  tearDown(() async {
    await getIt.unregister<AppEnvironment>();
    await getIt.unregister<OtpBloc>();
  });

  // The countdown and the spinner never settle, so frames are pumped by hand.
  Future<void> pumpScreen(WidgetTester tester, Stream<OtpState> states) async {
    whenListen(bloc, states, initialState: const OtpState.initial());
    await tester.pumpWidget(
      ThemeProvider(child: wrapApp(const OtpScreen(phone: '+79991234567'))),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  // Removes the screen so its countdown timer is cancelled before the test ends.
  Future<void> unmount(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpWidget(const SizedBox());
  }

  testWidgets('a rejected code is reported under the boxes', (tester) async {
    await pumpScreen(
      tester,
      Stream.value(const OtpState.failure(UnauthorizedException())),
    );

    final context = tester.element(find.byType(OtpScreen));
    expect(find.text(Localizer.of(context).otpInvalid), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('any other failure shows its own message', (tester) async {
    await pumpScreen(
      tester,
      Stream.value(const OtpState.failure(NoInternetException())),
    );

    final context = tester.element(find.byType(OtpScreen));
    expect(find.text(Localizer.of(context).otpInvalid), findsNothing);
    expect(
      find.text(UikitLocalizer.of(context).errorMessageNoConnection),
      findsOneWidget,
    );

    await unmount(tester);
  });

  testWidgets('Continue is disabled until a code is entered', (tester) async {
    await pumpScreen(tester, const Stream.empty());

    final button = tester.widget<AppElevatedButton>(
      find.byType(AppElevatedButton),
    );
    expect(button.enabled, isFalse);

    await unmount(tester);
  });

  testWidgets('Continue shows the verification in progress', (tester) async {
    await pumpScreen(tester, Stream.value(const OtpState.loading()));

    final button = tester.widget<AppElevatedButton>(
      find.byType(AppElevatedButton),
    );
    expect(button.loading, isTrue);

    await unmount(tester);
  });

  testWidgets('Continue follows an edit of the code after a failure', (
    tester,
  ) async {
    final states = StreamController<OtpState>();
    addTearDown(states.close);
    await pumpScreen(tester, states.stream);

    bool continueEnabled() => tester
        .widget<AppElevatedButton>(find.byType(AppElevatedButton))
        .enabled;
    Future<void> type(int box, String digit) async {
      await tester.enterText(find.byType(TextField).at(box), digit);
      await tester.pump();
    }

    for (final (box, digit) in '1234'.split('').indexed) {
      await type(box, digit);
    }
    states.add(const OtpState.failure(NoInternetException()));
    await tester.pump();
    expect(continueEnabled(), isTrue);

    await type(3, '');
    expect(continueEnabled(), isFalse);

    await type(3, '5');
    expect(continueEnabled(), isTrue);
    verify(
      () => bloc.add(
        const OtpEvent.submitted(phone: '+79991234567', otp: '1235'),
      ),
    ).called(1);

    await unmount(tester);
  });
}
