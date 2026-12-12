import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/features/note/ui/feed/bloc/notes_feed_bloc.dart';
import 'package:starter/features/note/ui/feed/widget/notes_feed_list.dart';
import 'package:starter/features/note/ui/feed/widget/notes_feed_loading_skeleton.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/widgets/size/fill_remaining_scroll_view.dart';
import 'package:starter_uikit/widgets/status/empty_information_body.dart';
import 'package:starter_uikit/widgets/status/failure_widget.dart';

// The one switch on the feed status. Empty and failure bodies scroll so
// pull-to-refresh still works on them.
class NotesFeedStatusBody extends StatelessWidget {
  const NotesFeedStatusBody({required this.state, super.key});

  final NotesFeedState state;

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);

    return switch (state.status) {
      LoadingNotesFeedStatus() => const NotesFeedLoadingSkeleton(),
      ResultsNotesFeedStatus(:final data) when data.isEmpty =>
        FillRemainingScrollView(
          child: EmptyInformationBody(
            text: switch (state.isFiltered) {
              true => localizer.noResultsFound,
              false => localizer.noNotesYet,
            },
          ),
        ),
      ResultsNotesFeedStatus(
        :final data,
        :final loadMoreState,
        :final loadMoreException,
      ) =>
        NotesFeedList(
          data: data,
          loadMoreState: loadMoreState,
          loadMoreException: loadMoreException,
        ),
      FailureNotesFeedStatus(:final exception) => FillRemainingScrollView(
        child: FailureWidget.large(
          exception: exception,
          onRetry: () => context.read<NotesFeedBloc>().add(
            const NotesFeedEvent.requested(),
          ),
        ),
      ),
    };
  }
}
