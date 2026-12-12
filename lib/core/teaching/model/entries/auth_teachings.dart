import 'package:starter/core/router/app_router.dart';
import 'package:starter/core/teaching/model/teaching.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/model/teaching_topic.dart';

const authTeachings = <Teaching>[
  Teaching(
    id: 'double-submit',
    pattern: 'A second tap is dropped',
    summary:
        'Login, OTP submit and resend, registration, task create and delete '
        'run with droppable(), so a tap during a call is ignored. Each has a '
        'test that dispatches twice while the call is held and expects one.',
    topic: TeachingTopic.forms,
    ruleIds: ['BLOC-14'],
    sources: [
      'lib/features/auth/ui/login/bloc/login_bloc.dart',
      'test/features/auth/bloc/login_bloc_test.dart',
      'packages/starter_test_support/lib/dispatch_twice_while_held.dart',
    ],
    screens: {
      TeachingScreen.login,
      TeachingScreen.otp,
      TeachingScreen.registration,
      TeachingScreen.taskCreate,
      TeachingScreen.taskDetails,
    },
    route: TaskCreateRoute(),
  ),
  Teaching(
    id: 'auth-status-navigation',
    pattern: 'Navigation follows the auth status',
    summary:
        'No screen navigates after sign-in or sign-out: GlobalRouteWrapper '
        'listens to AuthBloc and replaces the stack. Sign-out clears the '
        'token first and revokes it on the server in the background.',
    topic: TeachingTopic.navigation,
    ruleIds: ['A3', 'BLOC-6'],
    sources: [
      'lib/features/application/global/widget/global_route_wrapper.dart',
      'lib/features/auth/domain/auth_repository.dart',
    ],
    screens: {
      TeachingScreen.login,
      TeachingScreen.otp,
      TeachingScreen.registration,
      TeachingScreen.profile,
    },
  ),
  Teaching(
    id: 'otp-mock-sentinel',
    pattern: 'Sentinel code in the auth twin',
    summary:
        'In the mock environment the code 0000 is refused with the '
        "backend's message and any other code signs in. The sentinel is a "
        'named constant in MockAuthScenarios.',
    topic: TeachingTopic.data,
    ruleIds: ['M6', 'M7'],
    sources: [
      'lib/features/auth/data/mock/mock_auth_scenarios.dart',
      'lib/features/auth/data/mock/mock_auth_unauthorized_data_source.dart',
    ],
    screens: {TeachingScreen.otp},
  ),
  Teaching(
    id: 'environment-dev-menu',
    pattern: 'Environment as a value variant',
    summary:
        'AppEnvironment.prod/dev/mock are one class with different values, '
        'and fromName picks one. Tap this screen 7 times to open the dev '
        'menu and switch it.',
    topic: TeachingTopic.devTools,
    ruleIds: ['POLY-2', 'POLY-3'],
    sources: [
      'lib/features/application/environment/model/app_environment.dart',
      'lib/features/application/environment/ui/switcher/widget/dev_mode_activator.dart',
      'lib/features/application/environment/ui/dev_menu/widget/dev_menu_sheet.dart',
    ],
    screens: {TeachingScreen.login, TeachingScreen.registration},
  ),
];
