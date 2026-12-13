import 'package:flutter_test/flutter_test.dart';
import 'package:starter/core/environment/model/app_environment.dart';
import 'package:starter/core/global/global_variables.dart';
import 'package:starter/core/teaching/model/teaching_catalog.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/ui/sheet/widget/teaching_sheet.dart';
import 'package:starter/features/account/ui/profile/bloc/user_bloc.dart';

import '../../features/account/model/profile_mock_models.dart';
import '../../features/account/support/profile_screen_harness.dart';
import '../../support/environment.dart';

const _whyTooltip = 'Why is this built this way?';

void main() {
  Future<void> pumpProfile(WidgetTester tester) => ProfileScreenHarness(
    UserState.success(ProfileMockModels.user),
  ).pump(tester);

  test('the former Settings teachings explain the profile screen', () {
    final ids = TeachingCatalog.forScreen(
      TeachingScreen.profile,
    ).map((teaching) => teaching.id);

    expect(
      ids,
      containsAll([
        'settings-data-source-roles',
        'request-log-redaction',
        'request-log-capture',
        'connectivity-banner',
        'cleartext-interceptor',
      ]),
    );
  });

  group('ProfileScreen Why button', () {
    tearDown(() => getIt.unregister<AppEnvironment>());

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
