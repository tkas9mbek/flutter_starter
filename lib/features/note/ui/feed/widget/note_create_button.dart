import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:starter/core/router/app_router.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter/features/note/ui/common/model/note_kind_ui_model.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/widgets/button/app_add_button.dart';
import 'package:starter_uikit/widgets/dialogs/bottom_sheet_screen.dart';
import 'package:starter_uikit/widgets/dialogs/dropdown_bottom_sheet.dart';

class NoteCreateButton extends StatelessWidget {
  const NoteCreateButton({super.key});

  static const creatableKinds = NoteKind.values;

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
    return AppAddButton(
      tooltip: Localizer.of(context).newNote,
      onPressed: () => pickKind(context),
    );
  }
}
