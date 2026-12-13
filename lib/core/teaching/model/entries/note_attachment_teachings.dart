import 'package:starter/core/router/app_router.dart';
import 'package:starter/core/teaching/model/teaching.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/model/teaching_topic.dart';

// Memory attachments: live in the editor, which the feed's + button opens.
const noteAttachmentTeachings = <Teaching>[
  Teaching(
    id: 'attachment-picker-strategy',
    pattern: 'Strategy chosen in DI (attachment picker)',
    summary:
        'Where files come from depends on the environment: the gallery, or '
        'canned files in the mock build. The module picks one; the repository '
        'holds the abstract type and never asks which.',
    topic: TeachingTopic.composition,
    ruleIds: ['POLY-8', 'A2', 'A5', 'M8', 'M10'],
    sources: [
      'lib/features/note/domain/attachment_picker_data_source.dart',
      'lib/features/note/data/device_attachment_picker_data_source.dart',
      'lib/features/note/data/mock/mock_attachment_picker_data_source.dart',
      'lib/features/note/configs/note_module.dart',
    ],
    screens: {TeachingScreen.noteEditor},
    route: NotesFeedRoute(),
  ),
  Teaching(
    id: 'attachment-kind-strategy',
    pattern: 'Strategy per attachment kind',
    summary:
        'NoteAttachmentStrategy.from picks a class per kind for the size check '
        'and the upload content type; NoteAttachmentKindUiModel.from picks the '
        'row label and icon. One switch per concern, none in the widgets.',
    topic: TeachingTopic.branching,
    ruleIds: ['POLY-1', 'POLY-3', 'POLY-4', 'POLY-7', 'S8', 'S9'],
    sources: [
      'lib/features/note/model/note_attachment_strategy.dart',
      'lib/features/note/model/note_attachment_kind.dart',
      'lib/features/note/ui/editor/model/note_attachment_kind_ui_model.dart',
      'lib/features/note/data/api_note_data_source.dart',
    ],
    screens: {TeachingScreen.noteEditor, TeachingScreen.noteDetails},
    route: NotesFeedRoute(),
  ),
  Teaching(
    id: 'attachment-upload-progress',
    pattern: 'Upload progress in the mock twin',
    summary:
        'The twin waits once per progress step, so the bar moves in the mock '
        'build. Pick a second photo to see the server refuse it with 413, and '
        'a second video to see it rejected before it is sent.',
    topic: TeachingTopic.data,
    ruleIds: ['M3', 'M6', 'M7', 'BLOC-14'],
    sources: [
      'lib/features/note/data/mock/mock_note_data_source.dart',
      'lib/features/note/data/mock/mock_note_scenarios.dart',
      'lib/features/note/ui/editor/bloc/note_attachments_bloc.dart',
    ],
    screens: {TeachingScreen.noteEditor},
    route: NotesFeedRoute(),
  ),
  Teaching(
    id: 'attachment-upload-request-log',
    pattern: 'Uploads in the request log',
    summary:
        'The API data source sends a multipart body and reports progress '
        'through ApiClient. Mock twins never touch Dio, so uploads reach the '
        'request log only outside the mock environment.',
    topic: TeachingTopic.devTools,
    ruleIds: ['POLY-8', 'M1'],
    sources: [
      'lib/features/note/data/api_note_data_source.dart',
      'packages/starter_toolkit/lib/data/client/api_client.dart',
    ],
    screens: {TeachingScreen.noteEditor},
  ),
  Teaching(
    id: 'attachment-ids-through-screen',
    pattern: 'Two BLoCs joined by the screen',
    summary:
        'NoteAttachmentsBloc uploads files; NoteEditorBloc saves the note. '
        'The screen reads the finished upload ids and puts them in the save '
        'request, so neither BLoC knows the other.',
    topic: TeachingTopic.forms,
    ruleIds: ['A3', 'BLOC-14'],
    sources: [
      'lib/features/note/ui/editor/screen/note_editor_screen.dart',
      'lib/features/note/ui/editor/bloc/note_attachments_bloc.dart',
    ],
    screens: {TeachingScreen.noteEditor},
    route: NotesFeedRoute(),
  ),
];
