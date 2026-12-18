import 'package:flutter/material.dart';
import 'package:starter/features/task/model/task.dart';
import 'package:starter/features/task/ui/common/widget/task_list_item_tile.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/widgets/misc/bordered_card.dart';
import 'package:starter_uikit/widgets/status/empty_information_body.dart';

class SearchSuggestionsList extends StatelessWidget {
  const SearchSuggestionsList({required this.tasks, super.key});

  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return EmptyInformationBody(text: Localizer.of(context).noResultsFound);
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: tasks.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) =>
          BorderedCard(child: TaskListItemTile(task: tasks[index])),
    );
  }
}
