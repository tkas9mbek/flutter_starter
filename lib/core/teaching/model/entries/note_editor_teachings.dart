import 'package:starter/core/router/app_router.dart';
import 'package:starter/core/teaching/model/teaching.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/model/teaching_topic.dart';

// The editor needs a kind argument, so its live example is the feed, where
// the + button opens it.
const noteEditorTeachings = <Teaching>[
  Teaching(
    id: 'note-editor-ui-model',
    pattern: 'Behavior variant with a template method',
    summary:
        'NoteEditorUiModel.from picks a private subclass per kind. Each adds '
        'its fields and builds its request; @nonVirtual fields fixes the order.',
    topic: TeachingTopic.branching,
    ruleIds: ['POLY-3', 'POLY-5', 'POLY-9', 'POLY-10', 'UI-8'],
    sources: [
      'lib/features/note/ui/editor/model/note_editor_ui_model.dart',
      'lib/features/note/ui/editor/widget/note_editor_field_view.dart',
    ],
    screens: {TeachingScreen.noteEditor},
    route: NotesFeedRoute(),
  ),
  Teaching(
    id: 'note-rules',
    pattern: 'Function-type strategy',
    summary:
        'A rule is a function from a request to an issue. Each kind has a list '
        'of rules, and NoteCreateRequest.issues runs the right one.',
    topic: TeachingTopic.composition,
    ruleIds: ['POLY-1', 'POLY-9', 'S8'],
    sources: [
      'lib/features/note/model/note_rules.dart',
      'lib/features/note/model/note_create_request.dart',
    ],
    screens: {TeachingScreen.noteEditor},
    route: NotesFeedRoute(),
  ),
  Teaching(
    id: 'note-rules-null-object',
    pattern: 'Null Object (empty rule list)',
    summary:
        'A task has no rules, so its list is empty rather than null. The '
        'caller runs every list the same way and never checks for null.',
    topic: TeachingTopic.composition,
    ruleIds: ['POLY-9'],
    sources: ['lib/features/note/model/note_rules.dart'],
    screens: {TeachingScreen.noteEditor},
    route: NotesFeedRoute(),
  ),
  Teaching(
    id: 'note-issue-ui-model',
    pattern: 'Domain issue mapped to a form field',
    summary:
        'The BLoC emits NoteIssue values. NoteIssueUiModel.from gives each a '
        'field name and a localized message, and the screen shows it there.',
    topic: TeachingTopic.branching,
    ruleIds: ['POLY-4', 'A7', 'BLOC-5'],
    sources: [
      'lib/features/note/ui/editor/model/note_issue_ui_model.dart',
      'lib/features/note/ui/editor/screen/note_editor_screen.dart',
    ],
    screens: {TeachingScreen.noteEditor},
    route: NotesFeedRoute(),
  ),
  Teaching(
    id: 'link-preview-state',
    pattern: 'Sealed state, one consumer',
    summary:
        'LinkPreviewCard is the only widget that draws the preview, so it '
        'switches on the state itself. No UI model is needed.',
    topic: TeachingTopic.branching,
    ruleIds: ['POLY-2', 'BLOC-7', 'EXC-5'],
    sources: [
      'lib/features/note/ui/editor/bloc/link_preview_bloc.dart',
      'lib/features/note/ui/editor/widget/link_preview_card.dart',
    ],
    screens: {TeachingScreen.noteEditor},
    route: NotesFeedRoute(),
  ),
  Teaching(
    id: 'link-preview-cache',
    pattern: 'Cache as a collaborator',
    summary:
        'The repository asks RepositoryCache for a preview by URL. The same '
        'link typed twice is fetched once.',
    topic: TeachingTopic.data,
    ruleIds: ['ARCH-9', 'A4'],
    sources: [
      'lib/features/note/domain/note_repository.dart',
      'lib/features/note/configs/note_module.dart',
    ],
    screens: {TeachingScreen.noteEditor},
    route: NotesFeedRoute(),
  ),
  Teaching(
    id: 'note-editor-droppable',
    pattern: 'Droppable submit',
    summary:
        'Save runs with droppable(), so a second tap while the first save is '
        'in flight is ignored. One tap, one note.',
    topic: TeachingTopic.data,
    ruleIds: ['BLOC-14'],
    sources: ['lib/features/note/ui/editor/bloc/note_editor_bloc.dart'],
    screens: {TeachingScreen.noteEditor},
    route: NotesFeedRoute(),
  ),
];
