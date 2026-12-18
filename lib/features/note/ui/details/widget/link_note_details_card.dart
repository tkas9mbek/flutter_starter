import 'package:flutter/material.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/widgets/misc/grouped_row.dart';
import 'package:starter_uikit/widgets/misc/grouped_rows_card.dart';

class LinkNoteDetailsCard extends StatelessWidget {
  const LinkNoteDetailsCard({required this.note, super.key});

  final LinkNote note;

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);

    return GroupedRowsCard(
      children: [
        GroupedRow(icon: UiSvgIcons.globeLanguage, title: note.url),
        switch (note.preview) {
          final preview? => GroupedRow(
            icon: UiSvgIcons.documentGlyph,
            title: preview.title,
            subtitle: preview.description,
            value: preview.host,
          ),
          null => GroupedRow(
            icon: UiSvgIcons.documentGlyph,
            title: localizer.noteNoPreview,
          ),
        },
      ],
    );
  }
}
