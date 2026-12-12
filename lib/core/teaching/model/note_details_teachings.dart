import 'package:starter/core/router/app_router.dart';
import 'package:starter/core/teaching/model/teaching.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/model/teaching_topic.dart';

// A details screen needs a note to open, so live links go to the feed.
const noteDetailsTeachings = <Teaching>[
  Teaching(
    id: 'note-available-actions',
    pattern: 'Available actions: domain getter + behavior UI model',
    summary:
        'Note.actions decides which actions a note offers; '
        'NoteActionUiModel gives each its label and the event it sends.',
    topic: TeachingTopic.branching,
    ruleIds: ['POLY-3', 'POLY-5', 'S8', 'ARCH-4'],
    sources: [
      'lib/features/note/model/note.dart',
      'lib/features/note/ui/details/model/note_action_ui_model.dart',
      'lib/features/note/ui/details/widget/note_actions_bar.dart',
    ],
    screens: {TeachingScreen.noteDetails},
    route: NotesFeedRoute(),
  ),
  Teaching(
    id: 'note-details-sections',
    pattern: 'Per-kind details in one exhaustive switch',
    summary:
        'NoteDetailsBody switches on the note variant once, with no default '
        'arm. Title, text and actions are shared by every kind.',
    topic: TeachingTopic.branching,
    ruleIds: ['POLY-1', 'POLY-2', 'POLY-7'],
    sources: ['lib/features/note/ui/details/widget/note_details_body.dart'],
    screens: {TeachingScreen.noteDetails},
    route: NotesFeedRoute(),
  ),
  Teaching(
    id: 'note-details-status',
    pattern: 'Nested status union',
    summary:
        'The note sits beside a status that goes idle, working, deleted or '
        'failure, so a failed action still shows the note.',
    topic: TeachingTopic.data,
    ruleIds: ['BLOC-5', 'BLOC-7', 'EXC-5'],
    sources: [
      'lib/features/note/ui/details/bloc/note_details_event_state.dart',
      'lib/features/note/ui/details/screen/note_details_screen.dart',
    ],
    screens: {TeachingScreen.noteDetails},
    route: NotesFeedRoute(),
  ),
  Teaching(
    id: 'note-details-droppable',
    pattern: 'droppable() on actions',
    summary:
        'Complete, toggle, refresh and delete ignore a second tap while one '
        'runs, so a double tap sends one request.',
    topic: TeachingTopic.data,
    ruleIds: ['BLOC-14'],
    sources: ['lib/features/note/ui/details/bloc/note_details_bloc.dart'],
    screens: {TeachingScreen.noteDetails},
    route: NotesFeedRoute(),
  ),
];
