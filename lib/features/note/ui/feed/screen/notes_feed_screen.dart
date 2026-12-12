import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/core/global/global_variables.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/ui/sheet/widget/teaching_button.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter/features/note/ui/feed/bloc/notes_feed_bloc.dart';
import 'package:starter/features/note/ui/feed/widget/note_create_button.dart';
import 'package:starter/features/note/ui/feed/widget/note_kind_filter_chips.dart';
import 'package:starter/features/note/ui/feed/widget/notes_feed_search_field.dart';
import 'package:starter/features/note/ui/feed/widget/notes_feed_status_body.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/widgets/app_bar/title_app_bar.dart';
import 'package:starter_uikit/widgets/misc/unfocus_area.dart';
import 'package:starter_uikit/widgets/screen/multi_bloc_refresh_indicator.dart';

@RoutePage()
class NotesFeedScreen extends StatelessWidget {
  const NotesFeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          getIt<NotesFeedBloc>()..add(const NotesFeedEvent.requested()),
      child: const _NotesFeedView(),
    );
  }
}

class _NotesFeedView extends StatelessWidget {
  const _NotesFeedView();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<NotesFeedBloc>();

    return UnfocusArea(
      child: Scaffold(
        appBar: TitleAppBar(
          title: Localizer.of(context).notebook,
          actions: const [TeachingButton(screen: TeachingScreen.notesFeed)],
        ),
        floatingActionButton: const NoteCreateButton(),
        body: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: NotesFeedSearchField(),
            ),
            BlocSelector<NotesFeedBloc, NotesFeedState, NoteKind?>(
              selector: (state) => state.kind,
              builder: (context, kind) => NoteKindFilterChips(
                selected: kind,
                onSelected: (kind) =>
                    bloc.add(NotesFeedEvent.kindFilterChanged(kind)),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: MultiBlocRefreshIndicator(
                blocs: [bloc],
                onRefresh: () async =>
                    bloc.add(const NotesFeedEvent.refreshed()),
                child: BlocBuilder<NotesFeedBloc, NotesFeedState>(
                  builder: (context, state) =>
                      NotesFeedStatusBody(state: state),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
