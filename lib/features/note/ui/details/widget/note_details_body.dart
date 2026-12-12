import 'package:flutter/material.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/ui/details/bloc/note_details_bloc.dart';
import 'package:starter/features/note/ui/details/widget/checklist_items_card.dart';
import 'package:starter/features/note/ui/details/widget/event_note_details_card.dart';
import 'package:starter/features/note/ui/details/widget/link_note_details_card.dart';
import 'package:starter/features/note/ui/details/widget/memory_note_details_card.dart';
import 'package:starter/features/note/ui/details/widget/note_actions_bar.dart';
import 'package:starter/features/note/ui/details/widget/task_note_details_card.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/misc/app_card.dart';

// The one switch on the note variant for its details; the title, the text
// and the actions are the same for every kind. An unknown kind shows only those.
class NoteDetailsBody extends StatelessWidget {
  const NoteDetailsBody({required this.note, required this.state, super.key});

  final Note note;
  final NoteDetailsState state;

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);
    final theme = ThemeProvider.of(context).theme;
    final textStyles = ThemeProvider.of(context).textStyles;
    final Widget? kindDetails = switch (note) {
      final TaskNote task => TaskNoteDetailsCard(note: task),
      final EventNote event => EventNoteDetailsCard(note: event),
      final MemoryNote memory => MemoryNoteDetailsCard(note: memory),
      final ChecklistNote checklist => ChecklistItemsCard(
        note: checklist,
        enabled: !state.isWorking,
      ),
      final LinkNote link => LinkNoteDetailsCard(note: link),
      UnknownNote() => null,
    };

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(note.title, style: textStyles.mediumTitle20),
        if (kindDetails != null) ...[const SizedBox(height: 24), kindDetails],
        if (note.text.isNotEmpty) ...[
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              localizer.description,
              style: textStyles.mediumBody13.copyWith(
                color: theme.textSecondary,
              ),
            ),
          ),
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Text(note.text, style: textStyles.regularBody14),
          ),
        ],
        const SizedBox(height: 24),
        NoteActionsBar(note: note, state: state),
      ],
    );
  }
}
