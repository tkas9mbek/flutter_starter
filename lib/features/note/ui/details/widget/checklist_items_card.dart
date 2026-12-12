import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/features/note/model/checklist_item.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/ui/details/bloc/note_details_bloc.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/form/app_checkbox.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';
import 'package:starter_uikit/widgets/misc/grouped_rows_card.dart';
import 'package:starter_uikit/widgets/misc/status_pill.dart';

// One row per item; a tap saves the flipped item. Rows are disabled while
// any action on the note runs.
class ChecklistItemsCard extends StatelessWidget {
  const ChecklistItemsCard({
    required this.note,
    required this.enabled,
    super.key,
  });

  final ChecklistNote note;
  final bool enabled;

  void _toggle(BuildContext context, ChecklistItem item) =>
      context.read<NoteDetailsBloc>().add(
        NoteDetailsEvent.checklistItemToggled(
          note.id,
          item.id,
          isDone: !item.isDone,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);
    final theme = ThemeProvider.of(context).theme;

    return GroupedRowsCard(
      children: [
        AppListTile(
          title: localizer.noteKindChecklist,
          trailing: StatusPill(
            label: localizer.noteChecklistProgress(
              note.doneCount,
              note.items.length,
            ),
            color: theme.info,
          ),
        ),
        for (final item in note.items) ...[
          AppListTile(
            title: item.text,
            trailing: AppCheckBox(selected: item.isDone, enabled: enabled),
            onTap: enabled ? () => _toggle(context, item) : null,
          ),
        ],
      ],
    );
  }
}
