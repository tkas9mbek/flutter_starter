import 'package:starter/core/router/app_router.dart';
import 'package:starter/core/teaching/model/entries/account_teachings.dart';
import 'package:starter/core/teaching/model/entries/auth_teachings.dart';
import 'package:starter/core/teaching/model/entries/note_attachment_teachings.dart';
import 'package:starter/core/teaching/model/entries/note_details_teachings.dart';
import 'package:starter/core/teaching/model/entries/note_editor_teachings.dart';
import 'package:starter/core/teaching/model/entries/platform_teachings.dart';
import 'package:starter/core/teaching/model/entries/task_teachings.dart';
import 'package:starter/core/teaching/model/entries/testing_teachings.dart';
import 'package:starter/core/teaching/model/teaching.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/model/teaching_topic.dart';

/// Every pattern the app teaches; Why sheets and the Patterns screen read only this list.
abstract final class TeachingCatalog {
  static const all = <Teaching>[
    ..._branching,
    ..._composition,
    ..._navigation,
    ..._notesFeed,
    ...taskTeachings,
    ...authTeachings,
    ...accountTeachings,
    ...platformTeachings,
    ...testingTeachings,
    ...noteDetailsTeachings,
    ...noteEditorTeachings,
    ...noteAttachmentTeachings,
  ];

  static List<Teaching> forScreen(TeachingScreen screen) =>
      all.where((teaching) => teaching.screens.contains(screen)).toList();

  /// Topics that have at least one teaching, in declaration order.
  static List<TeachingTopic> get topics => TeachingTopic.values
      .where((topic) => all.any((teaching) => teaching.topic == topic))
      .toList();

  static List<Teaching> forTopic(TeachingTopic topic) =>
      all.where((teaching) => teaching.topic == topic).toList();
}

// Top-level lists keep the class small as each step adds its entries.
const _branching = <Teaching>[
  Teaching(
    id: 'inline-if',
    pattern: 'Inline if / ternary',
    summary:
        'Two simple values that change one style get a plain ternary. '
        'A type for them would add code without removing a switch.',
    topic: TeachingTopic.branching,
    ruleIds: ['POLY-2'],
    sources: ['lib/features/task/ui/common/widget/task_status_pill.dart'],
    screens: {TeachingScreen.tasksList, TeachingScreen.taskDetails},
    route: CalendarRoute(),
  ),
  Teaching(
    id: 'sealed-switch',
    pattern: 'Sealed class + one exhaustive switch',
    summary:
        'A closed set drawn in one place is switched once, with no default '
        'arm. A new case breaks the build until it is drawn.',
    topic: TeachingTopic.branching,
    ruleIds: ['POLY-2', 'POLY-7', 'BLOC-7'],
    sources: [
      'lib/features/task/ui/calendar/widget/calendar_status_body.dart',
      'lib/features/application/shell/screen/authenticated_wrapper.dart',
    ],
    screens: {TeachingScreen.calendar},
    route: CalendarRoute(),
  ),
];

const _composition = <Teaching>[
  Teaching(
    id: 'di-strategy',
    pattern: 'Strategy chosen in DI',
    summary:
        'Behavior that varies by environment is an abstract type the module '
        'injects. The repository never asks which data source it got.',
    topic: TeachingTopic.composition,
    ruleIds: ['POLY-8', 'A5', 'M10'],
    sources: [
      'lib/features/task/configs/task_module.dart',
      'lib/core/di/mock_or_prod.dart',
    ],
    screens: {TeachingScreen.tasksList},
  ),
  Teaching(
    id: 'executor-decorator',
    pattern: 'Decorator (executor chain)',
    summary:
        'Error mapping and retry wrap the raw executor in the module, one '
        'layer each. Reads get retry, writes do not.',
    topic: TeachingTopic.composition,
    ruleIds: ['POLY-9', 'ARCH-9'],
    sources: [
      'lib/features/account/configs/profile_module.dart',
      'packages/starter_toolkit/lib/data/repository_executor/repository_executor_decorator.dart',
    ],
    screens: {TeachingScreen.profile},
  ),
  Teaching(
    id: 'refreshable-mixin',
    pattern: 'Mixin (RefreshableBloc)',
    summary:
        'Pull-to-refresh plumbing is mixed into each BLoC that needs it. '
        'There is no base BLoC class to inherit from.',
    topic: TeachingTopic.composition,
    ruleIds: ['POLY-9'],
    sources: [
      'packages/starter_toolkit/lib/utils/bloc/refreshable_bloc.dart',
      'lib/features/task/ui/list/bloc/tasks_list_bloc.dart',
    ],
    screens: {TeachingScreen.tasksList, TeachingScreen.calendar},
    route: TasksListRoute(),
  ),
  Teaching(
    id: 'null-object',
    pattern: 'Null Object',
    summary:
        'MockNetworkBehavior.instant() is a real collaborator that never '
        'waits and never fails, so twins never check for null.',
    topic: TeachingTopic.composition,
    ruleIds: ['POLY-9', 'M5'],
    sources: [
      'packages/starter_toolkit/lib/data/mock/mock_network_behavior.dart',
    ],
    screens: {},
  ),
  Teaching(
    id: 'template-method',
    pattern: 'Template method (@nonVirtual)',
    summary:
        'AppModule.registerDependencies fixes the order: unregister, then '
        'register. Modules fill in the steps and cannot change the order.',
    topic: TeachingTopic.composition,
    ruleIds: ['POLY-9', 'POLY-10'],
    sources: ['lib/core/di/app_module.dart'],
    screens: {},
  ),
];

const _navigation = <Teaching>[
  Teaching(
    id: 'route-on-model',
    pattern: 'Route on the model',
    summary:
        'Each teaching carries its live-example route, so the sheet opens it '
        'without a switch. A null route means there is nothing to open.',
    topic: TeachingTopic.navigation,
    ruleIds: ['POLY-1'],
    sources: [
      'lib/core/teaching/model/teaching.dart',
      'lib/core/teaching/ui/sheet/widget/teaching_card.dart',
    ],
    screens: {TeachingScreen.patterns},
  ),
];

const _notesFeed = <Teaching>[
  Teaching(
    id: 'note-union',
    pattern: 'Sealed union read from JSON',
    summary:
        'The kind field picks the Note variant, so each kind serializes '
        'itself. A kind the app does not know yet becomes UnknownNote.',
    topic: TeachingTopic.branching,
    ruleIds: ['POLY-1', 'POLY-7', 'MODEL-1'],
    sources: ['lib/features/note/model/note.dart'],
    screens: {TeachingScreen.notesFeed},
    route: NotesFeedRoute(),
  ),
  Teaching(
    id: 'note-kind-ui-model',
    pattern: 'Value-variant UI model',
    summary:
        'NoteKindUiModel.from holds the only switch for a kind label and '
        'icon. The filter chips and later screens read its fields.',
    topic: TeachingTopic.branching,
    ruleIds: ['POLY-2', 'POLY-3', 'POLY-4', 'POLY-6', 'REUSE-1'],
    sources: [
      'lib/features/note/ui/feed/model/note_kind_ui_model.dart',
      'lib/features/note/ui/feed/widget/note_kind_filter_chips.dart',
    ],
    screens: {TeachingScreen.notesFeed},
    route: NotesFeedRoute(),
  ),
  Teaching(
    id: 'note-row-ui-model',
    pattern: 'Payload variant (row UI model)',
    summary:
        'NoteRowUiModel.from computes what a row shows: overdue, 2 of 4 '
        'done, file count, link host. The tile switches on it once.',
    topic: TeachingTopic.branching,
    ruleIds: ['POLY-3', 'POLY-5', 'POLY-6', 'POLY-7'],
    sources: [
      'lib/features/note/ui/feed/model/note_row_ui_model.dart',
      'lib/features/note/ui/feed/widget/note_feed_tile.dart',
    ],
    screens: {TeachingScreen.notesFeed},
    route: NotesFeedRoute(),
  ),
  Teaching(
    id: 'note-read-retry',
    pattern: 'Retry on reads, none on writes',
    summary:
        'The module builds two executor chains: reads retry, writes do not, '
        'so a retried save can never create a note twice.',
    topic: TeachingTopic.composition,
    ruleIds: ['POLY-9', 'ARCH-9', 'EXC-4'],
    sources: [
      'lib/features/note/configs/note_module.dart',
      'lib/features/note/domain/note_repository.dart',
    ],
    screens: {TeachingScreen.notesFeed},
    route: NotesFeedRoute(),
  ),
  Teaching(
    id: 'note-feed-pagination',
    pattern: 'Paged feed with search and filter',
    summary:
        'One private _load serves every first page; load-more is droppable '
        'and a failed page keeps the list and shows a retry row.',
    topic: TeachingTopic.data,
    ruleIds: ['PAG-2', 'PAG-4', 'PAG-6', 'PAG-7', 'PAG-8', 'BLOC-14'],
    sources: [
      'lib/features/note/ui/feed/bloc/notes_feed_bloc.dart',
      'lib/features/note/ui/feed/widget/notes_feed_list.dart',
    ],
    screens: {TeachingScreen.notesFeed},
    route: NotesFeedRoute(),
  ),
  Teaching(
    id: 'note-mock-sentinels',
    pattern: 'Sentinel inputs in the mock twin',
    summary:
        'Search "broken page" in the mock environment: page 1 loads and '
        'page 2 fails. Every sentinel is a named constant in the scenarios.',
    topic: TeachingTopic.data,
    ruleIds: ['M6', 'M7', 'M9'],
    sources: [
      'lib/features/note/data/mock/mock_note_scenarios.dart',
      'lib/features/note/data/mock/mock_note_data_source.dart',
    ],
    screens: {TeachingScreen.notesFeed},
    route: NotesFeedRoute(),
  ),
  Teaching(
    id: 'note-change-stream',
    pattern: 'Change stream across screens',
    summary:
        'The repository emits on every write and the feed refreshes on it. '
        'No BLoC knows another; the singleton repository connects them.',
    topic: TeachingTopic.data,
    ruleIds: ['A3', 'ARCH-2'],
    sources: [
      'lib/features/note/domain/note_repository.dart',
      'lib/features/note/ui/feed/bloc/notes_feed_bloc.dart',
    ],
    screens: {TeachingScreen.notesFeed},
    route: NotesFeedRoute(),
  ),
];
