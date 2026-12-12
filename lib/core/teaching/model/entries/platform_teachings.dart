import 'package:starter/core/router/app_router.dart';
import 'package:starter/core/teaching/model/teaching.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/model/teaching_topic.dart';

const platformTeachings = <Teaching>[
  Teaching(
    id: 'request-log-redaction',
    pattern: 'Request log redaction',
    summary:
        'Secrets are hidden before anything is stored: names match by suffix '
        '(token, password, otp) at any depth, in JSON, form text and the URL '
        'query. Bearer tokens and JWTs are masked inside any text.',
    topic: TeachingTopic.devTools,
    ruleIds: ['POLY-3'],
    sources: [
      'packages/request_logger/lib/interceptor/log_redaction.dart',
      'packages/request_logger/lib/interceptor/log_redactor.dart',
      'packages/request_logger/test/log_redactor_test.dart',
    ],
    screens: {TeachingScreen.settings},
  ),
  Teaching(
    id: 'request-log-capture',
    pattern: 'Attempt ids and a log store',
    summary:
        'Each attempt gets its own id in the request options, so a retry is '
        'a separate entry. Mock twins never touch Dio, so the log fills only '
        'in the dev environment.',
    topic: TeachingTopic.devTools,
    ruleIds: ['POLY-8', 'POLY-9'],
    sources: [
      'packages/request_logger/lib/capture/request_log_attempt_tracker.dart',
      'packages/request_logger/lib/store/request_log_store.dart',
      'packages/request_logger/lib/store/in_memory_request_log_store.dart',
      'lib/core/di/data_module.dart',
    ],
    screens: {TeachingScreen.settings},
  ),
  Teaching(
    id: 'connectivity-banner',
    pattern: 'Offline banner from a stream',
    summary:
        'ConnectivityCubit turns the online stream into hidden, offline and '
        'restored. The mock build replays a scripted sequence chosen in the '
        'module with mockOrProd.',
    topic: TeachingTopic.networking,
    ruleIds: ['POLY-8', 'M10', 'BLOC-4', 'T2'],
    sources: [
      'lib/core/connectivity/ui/banner/bloc/connectivity_cubit.dart',
      'lib/core/connectivity/ui/banner/widget/connectivity_banner.dart',
      'lib/core/connectivity/configs/connectivity_module.dart',
      'lib/core/connectivity/data/mock/mock_connectivity_data_source.dart',
      'test/core/connectivity/integration/integration_test.dart',
    ],
    screens: {TeachingScreen.settings},
  ),
  Teaching(
    id: 'cleartext-interceptor',
    pattern: 'Cleartext requests are rejected',
    summary:
        'CleartextInterceptor is first on the Dio chain and rejects any '
        'http:// call with a DevelopmentException before it leaves the app. '
        'Hosts in allowedHosts, such as localhost, still pass.',
    topic: TeachingTopic.networking,
    ruleIds: ['A6', 'POLY-9'],
    sources: [
      'packages/starter_toolkit/lib/data/interceptor/cleartext_interceptor.dart',
      'lib/core/data/dio_provider.dart',
    ],
    screens: {TeachingScreen.settings},
  ),
  Teaching(
    id: 'shared-token-refresh',
    pattern: 'One refresh for concurrent 401s',
    summary:
        'Each request carries the refresh generation it was sent in, so a '
        '401 from before the last refresh only replays. It is off until '
        'DataModule passes tryRefreshToken to DioProvider.',
    topic: TeachingTopic.networking,
    ruleIds: ['POLY-9'],
    sources: [
      'packages/starter_toolkit/lib/data/interceptor/auth_refresh_interceptor.dart',
      'packages/starter_toolkit/test/data/interceptor/auth_refresh_interceptor_test.dart',
      'lib/core/data/dio_provider.dart',
    ],
    screens: {},
  ),
  Teaching(
    id: 'refresh-blocs',
    pattern: 'refreshBlocs ends the spinner',
    summary:
        'Pull-to-refresh raises refreshing on each bloc and waits until all '
        'lower it, in try/finally. A throwing reload or a bloc closed '
        'mid-refresh can no longer leave the spinner stuck.',
    topic: TeachingTopic.composition,
    ruleIds: ['PAG-8', 'POLY-9', 'BLOC-1'],
    sources: [
      'packages/starter_toolkit/lib/utils/bloc/refresh_blocs.dart',
      'packages/starter_toolkit/lib/utils/bloc/refreshable_bloc.dart',
      'packages/starter_uikit/lib/widgets/screen/multi_bloc_refresh_indicator.dart',
    ],
    screens: {TeachingScreen.tasksList, TeachingScreen.calendar},
    route: TasksListRoute(),
  ),
  Teaching(
    id: 'paginated-data-ops',
    pattern: 'PaginatedData operations',
    summary:
        'remove, removeWhere, update and map change a loaded list and keep '
        'itemsCount and the page metadata right. fromApi reads pageLimit, so '
        'perPage is the real page size.',
    topic: TeachingTopic.data,
    ruleIds: ['PAG-2', 'PAG-5'],
    sources: [
      'packages/starter_toolkit/lib/utils/bloc/paginated_data.dart',
      'packages/starter_toolkit/test/utils/bloc/paginated_data_test.dart',
    ],
    screens: {},
  ),
];
