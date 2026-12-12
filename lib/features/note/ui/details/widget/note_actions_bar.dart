import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/ui/details/bloc/note_details_bloc.dart';
import 'package:starter/features/note/ui/details/model/note_action_ui_model.dart';
import 'package:starter/features/note/ui/details/widget/delete_note_dialog.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';
import 'package:starter_uikit/widgets/misc/grouped_rows_card.dart';

// Renders whatever `note.actions` offers; it never asks which kind it shows.
class NoteActionsBar extends StatelessWidget {
  const NoteActionsBar({required this.note, required this.state, super.key});

  final Note note;
  final NoteDetailsState state;

  Future<void> _run(BuildContext context, NoteActionUiModel action) async {
    if (action.needsConfirmation && !await DeleteNoteDialog.confirm(context)) {
      return;
    }
    if (!context.mounted) {
      return;
    }

    context.read<NoteDetailsBloc>().add(action.toEvent(note));
  }

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);
    final actions = note.actions
        .map((action) => NoteActionUiModel.from(action, localizer))
        .toList();

    if (actions.isEmpty) {
      return const SizedBox.shrink();
    }

    return GroupedRowsCard(
      children: [
        for (final action in actions) ...[
          AppListTile(
            icon: action.icon,
            title: action.label,
            danger: action.isDanger,
            loading: state.isRunning(action.action),
            onTap: state.isWorking ? null : () => _run(context, action),
          ),
        ],
      ],
    );
  }
}
