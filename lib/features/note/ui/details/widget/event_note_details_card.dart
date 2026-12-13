import 'package:flutter/material.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_toolkit/utils/date/date_time_functions.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';
import 'package:starter_uikit/widgets/misc/grouped_rows_card.dart';

class EventNoteDetailsCard extends StatelessWidget {
  const EventNoteDetailsCard({required this.note, super.key});

  final EventNote note;

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);

    return GroupedRowsCard(
      children: [
        AppListTile(
          icon: UiSvgIcons.calendarDates,
          title: localizer.date,
          value: getLocalizedDateLabel(context, note.startsAt),
        ),
        AppListTile(
          icon: UiSvgIcons.clockTime,
          title: localizer.noteTime,
          value: getFormattedTimeRange(note.startsAt, note.endsAt),
        ),
        if (note.location case final location?) ...[
          AppListTile(
            icon: UiSvgIcons.globeLanguage,
            title: localizer.noteLocation,
            value: location,
          ),
        ],
      ],
    );
  }
}
