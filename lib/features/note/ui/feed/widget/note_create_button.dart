import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:starter/core/router/app_router.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter/features/note/ui/feed/model/note_kind_ui_model.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/dialogs/bottom_sheet_screen.dart';
import 'package:starter_uikit/widgets/dialogs/dropdown_bottom_sheet.dart';
import 'package:starter_uikit/widgets/media/svg_icon.dart';

// Asks for a kind, then opens the editor for it.
class NoteCreateButton extends StatelessWidget {
  const NoteCreateButton({super.key});

  // Memory is left out until the editor can attach files to it.
  static const creatableKinds = [
    NoteKind.task,
    NoteKind.event,
    NoteKind.checklist,
    NoteKind.link,
  ];

  Future<void> pickKind(BuildContext context) async {
    final localizer = Localizer.of(context);
    final kind = await BottomSheetScreen.show<NoteKind>(
      context: context,
      builder: (context) => DropdownBottomSheet<NoteKind>(
        title: localizer.newNote,
        options: creatableKinds,
        optionLabelBuilder: (kind) =>
            NoteKindUiModel.from(kind, localizer).label,
      ),
    );
    if (kind == null || !context.mounted) {
      return;
    }

    await context.router.push(NoteEditorRoute(kind: kind));
  }

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;

    return FloatingActionButton(
      tooltip: Localizer.of(context).newNote,
      backgroundColor: theme.primary,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      onPressed: () => pickKind(context),
      child: SvgIcon(UiSvgIcons.plusSign, size: 24, color: theme.onPrimary),
    );
  }
}
