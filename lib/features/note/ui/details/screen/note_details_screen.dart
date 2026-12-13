import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/core/global/global_variables.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/ui/sheet/widget/teaching_button.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/ui/common/model/note_kind_ui_model.dart';
import 'package:starter/features/note/ui/details/bloc/note_details_bloc.dart';
import 'package:starter/features/note/ui/details/widget/note_details_body.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/widgets/app_bar/title_app_bar.dart';
import 'package:starter_uikit/widgets/status/notification_snack_bar.dart';

@RoutePage()
class NoteDetailsScreen extends StatelessWidget {
  const NoteDetailsScreen({required this.note, super.key});

  final Note note;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          getIt<NoteDetailsBloc>()..add(NoteDetailsEvent.opened(note)),
      child: _NoteDetailsView(openedNote: note),
    );
  }
}

class _NoteDetailsView extends StatelessWidget {
  const _NoteDetailsView({required this.openedNote});

  // Shown until the BLoC has handled `opened`.
  final Note openedNote;

  void _onStatusChanged(BuildContext context, NoteDetailsState state) {
    switch (state.status) {
      case DeletedNoteDetailsStatus():
        NotificationSnackBar.show(
          context,
          NotificationSnackBar.success(text: Localizer.of(context).noteDeleted),
        );
        unawaited(context.router.maybePop());
      case FailureNoteDetailsStatus(:final exception):
        NotificationSnackBar.showExceptionMessage(
          context,
          exception: exception,
        );
      case IdleNoteDetailsStatus() || WorkingNoteDetailsStatus():
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);

    return BlocConsumer<NoteDetailsBloc, NoteDetailsState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onStatusChanged,
      builder: (context, state) {
        final note = state.note ?? openedNote;
        final title = switch (note.kind) {
          final kind? => NoteKindUiModel.from(kind, localizer).label,
          null => localizer.noteDetails,
        };

        return Scaffold(
          appBar: TitleAppBar(
            title: title,
            actions: const [TeachingButton(screen: TeachingScreen.noteDetails)],
          ),
          body: NoteDetailsBody(note: note, state: state),
        );
      },
    );
  }
}
