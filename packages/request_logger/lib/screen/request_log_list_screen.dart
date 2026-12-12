import 'dart:async';

import 'package:flutter/material.dart';
import 'package:request_logger/controller/request_logger.dart';
import 'package:request_logger/data/request_log_entry.dart';
import 'package:request_logger/screen/request_log_details_screen.dart';
import 'package:request_logger/store/request_log_store.dart';
import 'package:request_logger/widget/request_log_list_item.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/app_bar/title_app_bar.dart';
import 'package:starter_uikit/widgets/misc/thin_horizontal_divider.dart';
import 'package:starter_uikit/widgets/status/empty_information_body.dart';

/// Lists every captured HTTP request, newest first, rebuilding on each store change.
class RequestLogListScreen extends StatelessWidget {
  /// [store] defaults to the one behind [RequestLogger.dioInterceptor].
  const RequestLogListScreen({this.store, super.key});

  final RequestLogStore? store;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final store = this.store ?? RequestLogger.instance.store;

    return Scaffold(
      backgroundColor: theme.background,
      appBar: TitleAppBar(
        title: 'Requests',
        actions: [
          IconButton(
            icon: Icon(Icons.delete_outline, color: theme.textPrimary),
            onPressed: store.clear,
          ),
        ],
      ),
      body: ValueListenableBuilder<List<RequestLogEntry>>(
        valueListenable: store.entries,
        builder: (context, entries, _) {
          if (entries.isEmpty) {
            return const EmptyInformationBody(text: 'No requests logged yet');
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: entries.length,
            separatorBuilder: (context, index) => const ThinHorizontalDivider(),
            itemBuilder: (context, index) => RequestLogListItem(
              entry: entries[index],
              onTap: () => _openDetails(context, entries[index]),
            ),
          );
        },
      ),
    );
  }

  void _openDetails(BuildContext context, RequestLogEntry entry) => unawaited(
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => RequestLogDetailsScreen(entry: entry),
      ),
    ),
  );
}
