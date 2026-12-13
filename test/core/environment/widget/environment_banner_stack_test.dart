import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:request_logger/widget/request_logger_button.dart';
import 'package:starter/core/connectivity/ui/banner/bloc/connectivity_cubit.dart';
import 'package:starter/core/connectivity/ui/banner/widget/connectivity_banner.dart';
import 'package:starter/core/environment/model/app_environment.dart';
import 'package:starter/core/environment/ui/switcher/bloc/environment_cubit.dart';
import 'package:starter/core/environment/ui/switcher/widget/environment_banner_stack.dart';
import 'package:starter_uikit/theme/theme_provider.dart';

import '../../../support/pump.dart';

class _FakeEnvironmentCubit extends MockCubit<AppEnvironment>
    implements EnvironmentCubit {}

void main() {
  const statusBar = EdgeInsets.only(top: 50);

  Future<double> pumpBanner(WidgetTester tester, AppEnvironment env) async {
    final cubit = _FakeEnvironmentCubit();
    whenListen(cubit, const Stream<AppEnvironment>.empty(), initialState: env);
    var contentTopInset = -1.0;

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(padding: statusBar),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: BlocProvider<EnvironmentCubit>.value(
            value: cubit,
            child: ThemeProvider(
              child: EnvironmentBannerStack(
                navigatorKey: GlobalKey<NavigatorState>(),
                child: Builder(
                  builder: (context) {
                    contentTopInset = MediaQuery.paddingOf(context).top;

                    return const Text('content');
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return contentTopInset;
  }

  testWidgets('floats the pill over a screen that keeps the whole window', (
    tester,
  ) async {
    final contentTopInset = await pumpBanner(tester, AppEnvironment.mock());

    expect(find.text('mock'), findsOneWidget);
    expect(contentTopInset, statusBar.top);
    expect(tester.getTopLeft(find.byKey(const ValueKey('app-content'))).dy, 0);
    // The pill ends above an app-bar title, which starts 12 below the inset.
    expect(
      tester.getBottomLeft(find.byType(RequestLoggerButton)).dy,
      lessThanOrEqualTo(statusBar.top + 12),
    );
  });

  testWidgets('shows no banner and keeps the status inset when hidden', (
    tester,
  ) async {
    final contentTopInset = await pumpBanner(tester, AppEnvironment.prod());

    expect(find.text('prod'), findsNothing);
    expect(contentTopInset, statusBar.top);
  });

  testWidgets('the offline banner label stays clear of the pill', (
    tester,
  ) async {
    final cubit = _FakeEnvironmentCubit();
    whenListen(
      cubit,
      const Stream<AppEnvironment>.empty(),
      initialState: AppEnvironment.mock(),
    );
    tester.view.padding = const FakeViewPadding(top: 150);
    addTearDown(tester.view.resetPadding);

    await tester.pumpWidget(
      BlocProvider<EnvironmentCubit>.value(
        value: cubit,
        child: wrapWidget(
          EnvironmentBannerStack(
            navigatorKey: GlobalKey<NavigatorState>(),
            child: const Column(
              children: [
                ConnectivityBanner(state: ConnectivityState.offline()),
              ],
            ),
          ),
        ),
      ),
    );

    final pill = tester.getRect(find.byType(RequestLoggerButton));
    final label = tester.getRect(
      find.descendant(
        of: find.byType(ConnectivityBanner),
        matching: find.byType(Text),
      ),
    );
    expect(label.top, greaterThanOrEqualTo(pill.bottom));
  });
}
