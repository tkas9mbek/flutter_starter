import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/features/note/ui/feed/bloc/notes_feed_bloc.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/form/controller_text_field.dart';
import 'package:starter_uikit/widgets/media/svg_icon.dart';

class NotesFeedSearchField extends StatefulWidget {
  const NotesFeedSearchField({super.key});

  @override
  State<NotesFeedSearchField> createState() => _NotesFeedSearchFieldState();
}

class _NotesFeedSearchFieldState extends State<NotesFeedSearchField> {
  final _queryController = TextEditingController();

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  void changeQuery(String query) =>
      context.read<NotesFeedBloc>().add(NotesFeedEvent.queryChanged(query));

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;

    return ControllerTextField(
      controller: _queryController,
      hint: Localizer.of(context).searchNotesHint,
      hasClearButton: true,
      textInputAction: TextInputAction.search,
      prefixIcon: SvgIcon(
        UiSvgIcons.searchGlyph,
        size: 20,
        color: theme.textTertiary,
      ),
      onChanged: changeQuery,
      onSubmitted: changeQuery,
    );
  }
}
