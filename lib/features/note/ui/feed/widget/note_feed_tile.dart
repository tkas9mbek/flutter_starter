import 'package:flutter/material.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/ui/common/model/note_kind_ui_model.dart';
import 'package:starter/features/note/ui/feed/model/note_row_ui_model.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_toolkit/utils/date/date_time_functions.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';
import 'package:starter_uikit/widgets/misc/status_pill.dart';

class NoteFeedTile extends StatelessWidget {
  const NoteFeedTile({required this.note, required this.now, super.key});

  final Note note;

  // Passed in so every row of one build judges "overdue" against one moment.
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);
    final theme = ThemeProvider.of(context).theme;
    final row = NoteRowUiModel.from(note, now: now);
    final icon = switch (note.kind) {
      final kind? => NoteKindUiModel.from(kind, localizer).icon,
      null => UiSvgIcons.documentGlyph,
    };
    final text = note.text.isEmpty ? null : note.text;

    final (:subtitle, :value, :pill) = switch (row) {
      TaskNoteRowUiModel(isDone: true) => (
        subtitle: text,
        value: null,
        pill: StatusPill(label: localizer.noteDone, color: theme.success),
      ),
      TaskNoteRowUiModel(isOverdue: true) => (
        subtitle: text,
        value: null,
        pill: StatusPill(label: localizer.noteOverdue, color: theme.error),
      ),
      TaskNoteRowUiModel(:final dueDate) => (
        subtitle: text,
        value: switch (dueDate) {
          final date? => localizer.noteDue(
            getLocalizedDateLabel(context, date),
          ),
          null => null,
        },
        pill: null,
      ),
      EventNoteRowUiModel(:final startsAt, :final endsAt, :final location) => (
        subtitle:
            '${getLocalizedDateLabel(context, startsAt)}, '
            '${getFormattedTimeRange(startsAt, endsAt)}',
        value: location,
        pill: null,
      ),
      MemoryNoteRowUiModel(:final count, :final hasVideo) => (
        subtitle: text,
        value: count == 0 ? null : localizer.noteAttachmentCount(count),
        pill: switch (hasVideo) {
          true => StatusPill(label: localizer.noteVideo, color: theme.info),
          false => null,
        },
      ),
      ChecklistNoteRowUiModel(:final done, :final total) => (
        subtitle: text,
        value: null,
        pill: StatusPill(
          label: localizer.noteChecklistProgress(done, total),
          color: theme.info,
        ),
      ),
      LinkNoteRowUiModel(:final host) => (
        subtitle: host,
        value: null,
        pill: null,
      ),
      UnknownNoteRowUiModel() => (subtitle: text, value: null, pill: null),
    };

    return AppListTile(
      icon: icon,
      title: note.title,
      subtitle: subtitle,
      value: value,
      trailing: pill,
    );
  }
}
