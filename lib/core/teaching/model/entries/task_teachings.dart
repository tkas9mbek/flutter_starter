import 'package:starter/core/router/app_router.dart';
import 'package:starter/core/teaching/model/teaching.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/model/teaching_topic.dart';

const taskTeachings = <Teaching>[
  Teaching(
    id: 'task-nested-status',
    pattern: 'Nested status union',
    summary:
        'CalendarState keeps the selected date while CalendarStatus moves '
        'between loading, success and failure. The body switches on the '
        'status once, with no default arm.',
    topic: TeachingTopic.branching,
    ruleIds: ['BLOC-4', 'BLOC-7', 'POLY-7'],
    sources: [
      'lib/features/task/ui/calendar/bloc/calendar_bloc.dart',
      'lib/features/task/ui/calendar/widget/calendar_status_body.dart',
    ],
    screens: {TeachingScreen.calendar},
    route: CalendarRoute(),
  ),
  Teaching(
    id: 'task-change-stream',
    pattern: 'Change stream across task screens',
    summary:
        'TaskRepository emits on every create and delete, and the list, '
        'calendar and search refresh on it. Create and details never tell '
        'another screen anything.',
    topic: TeachingTopic.data,
    ruleIds: ['A3', 'ARCH-2'],
    sources: [
      'lib/features/task/domain/task_repository.dart',
      'lib/features/task/ui/list/bloc/tasks_list_bloc.dart',
      'lib/features/task/ui/calendar/bloc/calendar_bloc.dart',
    ],
    screens: {
      TeachingScreen.tasksList,
      TeachingScreen.calendar,
      TeachingScreen.taskCreate,
      TeachingScreen.taskDetails,
    },
    route: TasksListRoute(),
  ),
  Teaching(
    id: 'task-search-transformers',
    pattern: 'Restartable search, droppable load-more',
    summary:
        'A newer query cancels the one in flight, and emit.isDone drops its '
        'late result. Load-more is droppable, so fast scrolling asks for one '
        'page at a time.',
    topic: TeachingTopic.data,
    ruleIds: ['BLOC-14', 'PAG-3', 'PAG-4'],
    sources: ['lib/features/task/ui/search/bloc/tasks_search_bloc.dart'],
    screens: {TeachingScreen.taskSearch},
    route: TasksSearchRoute(),
  ),
  Teaching(
    id: 'load-more-exception',
    pattern: 'Load-more error with its exception',
    summary:
        'A failed page keeps the loaded items and stores the AppException '
        'next to loadMoreState. PaginatedListView(exception:) shows its '
        'mapped message in FailureWidget.small with a retry.',
    topic: TeachingTopic.data,
    ruleIds: ['PAG-6', 'PAG-7', 'EXC-5'],
    sources: [
      'lib/features/task/ui/search/bloc/tasks_search_event_state.dart',
      'lib/features/task/ui/search/widget/search_results_list.dart',
      'packages/starter_uikit/lib/widgets/screen/paginated_list_view.dart',
    ],
    screens: {TeachingScreen.taskSearch},
    route: TasksSearchRoute(),
  ),
  Teaching(
    id: 'form-ui-model',
    pattern: 'Form UI model + AppForm',
    summary:
        'Field names are constants on the form class and fromForm builds the '
        'typed values once. AppForm stays quiet until the first submit, then '
        'validates on every edit.',
    topic: TeachingTopic.forms,
    ruleIds: ['UI-8'],
    sources: [
      'lib/features/task/ui/create/model/task_create_form.dart',
      'lib/features/task/ui/create/widget/task_create_form_fields.dart',
      'lib/features/auth/ui/login/model/login_form.dart',
    ],
    screens: {
      TeachingScreen.taskCreate,
      TeachingScreen.login,
      TeachingScreen.registration,
    },
    route: TaskCreateRoute(),
  ),
];
