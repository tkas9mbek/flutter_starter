import 'package:flutter/material.dart';
import 'package:starter/l10n/generated/l10n.dart';

class DeleteNoteDialog extends StatelessWidget {
  const DeleteNoteDialog({super.key});

  // Resolves to true only when the user confirms.
  static Future<bool> confirm(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => const DeleteNoteDialog(),
    );

    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);

    return AlertDialog(
      title: Text(localizer.noteActionDelete),
      content: Text(localizer.deleteNoteConfirmation),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(localizer.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(localizer.delete),
        ),
      ],
    );
  }
}
