import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/core/router/app_router.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/ui/feed/bloc/notes_feed_bloc.dart';
import 'package:starter/features/note/ui/feed/widget/note_day_header.dart';
import 'package:starter/features/note/ui/feed/widget/note_feed_tile.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/utils/bloc/bloc_load_state.dart';
import 'package:starter_toolkit/utils/bloc/paginated_data.dart';
import 'package:starter_toolkit/utils/date/date_time_extension.dart';
import 'package:starter_uikit/widgets/misc/app_card.dart';
import 'package:starter_uikit/widgets/screen/paginated_list_view.dart';

// Newest first, with a day header above the first note of each day. Requests
// the next page as the user scrolls; a failed page shows a retry row.
class NotesFeedList extends StatelessWidget {
  const NotesFeedList({
    required this.data,
    required this.loadMoreState,
    this.loadMoreException,
    super.key,
  });

  final PaginatedData<Note> data;
  final BlocLoadState loadMoreState;
  final AppException? loadMoreException;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return PaginatedListView<Note>(
      data: data,
      status: loadMoreState,
      exception: loadMoreException,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      onLoadMore: () => context.read<NotesFeedBloc>().add(
        const NotesFeedEvent.loadMoreRequested(),
      ),
      itemBuilder: (context, note, index) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_startsDay(data.items, index)) ...[
            NoteDayHeader(day: note.createdAt),
          ],
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppCard(
              onTap: () => context.router.push(NoteDetailsRoute(note: note)),
              child: NoteFeedTile(note: note, now: now),
            ),
          ),
        ],
      ),
    );
  }
}

bool _startsDay(List<Note> notes, int index) =>
    index == 0 || !notes[index - 1].createdAt.isSameDay(notes[index].createdAt);
