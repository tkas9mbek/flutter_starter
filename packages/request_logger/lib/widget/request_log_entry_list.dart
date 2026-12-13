import 'package:flutter/material.dart';
import 'package:request_logger/data/request_log_entry.dart';
import 'package:request_logger/strings/request_logger_strings.dart';
import 'package:request_logger/widget/request_log_list_item.dart';
import 'package:starter_uikit/widgets/misc/thin_horizontal_divider.dart';
import 'package:starter_uikit/widgets/status/empty_information_body.dart';

/// The visible calls, or why there are none: an empty log reads differently from a search that matched nothing.
class RequestLogEntryList extends StatelessWidget {
  const RequestLogEntryList({
    required this.entries,
    required this.isLogEmpty,
    required this.strings,
    required this.onOpened,
    super.key,
  });

  final List<RequestLogEntry> entries;
  final bool isLogEmpty;
  final RequestLoggerStrings strings;
  final ValueChanged<RequestLogEntry> onOpened;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return EmptyInformationBody(
        text: isLogEmpty ? strings.emptyList : strings.emptySearch,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: entries.length,
      separatorBuilder: (context, index) => const ThinHorizontalDivider(),
      itemBuilder: (context, index) {
        final entry = entries[index];

        return RequestLogListItem(
          key: ValueKey(entry.id),
          entry: entry,
          onTap: () => onOpened(entry),
        );
      },
    );
  }
}
