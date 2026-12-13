import 'dart:async';

import 'package:flutter/material.dart';
import 'package:request_logger/controller/request_logger.dart';
import 'package:request_logger/data/request_log_entry.dart';
import 'package:request_logger/data/request_log_filter.dart';
import 'package:request_logger/screen/request_log_details_screen.dart';
import 'package:request_logger/store/request_log_store.dart';
import 'package:request_logger/widget/request_log_entry_list.dart';
import 'package:request_logger/widget/request_log_filter_bar.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/app_bar/title_app_bar.dart';
import 'package:starter_uikit/widgets/media/svg_icon.dart';

/// Every captured HTTP request, newest first, with a search and a status filter; rows update live.
class RequestLogListScreen extends StatefulWidget {
  /// [logger] defaults to the one behind [RequestLogger.dioInterceptor]; [store] overrides its store.
  const RequestLogListScreen({this.logger, this.store, super.key});

  final RequestLogger? logger;
  final RequestLogStore? store;

  @override
  State<RequestLogListScreen> createState() => _RequestLogListScreenState();
}

class _RequestLogListScreenState extends State<RequestLogListScreen> {
  final _search = TextEditingController();
  var _filter = RequestLogFilter.all;

  RequestLogger get _logger => widget.logger ?? RequestLogger.instance;

  RequestLogStore get _store => widget.store ?? _logger.store;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _onFilterChanged(RequestLogFilter filter) =>
      setState(() => _filter = filter);

  List<RequestLogEntry> _visible(List<RequestLogEntry> entries) => entries
      .where((entry) => _filter.accepts(entry) && entry.matches(_search.text))
      .toList();

  void _openDetails(RequestLogEntry entry) => unawaited(
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => RequestLogDetailsScreen(entry: entry, logger: _logger),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final strings = _logger.strings;
    final store = _store;
    final onSettings = _logger.onSettings;

    return Scaffold(
      backgroundColor: theme.background,
      appBar: TitleAppBar(
        title: strings.title,
        actions: [
          if (onSettings != null) ...[
            IconButton(
              tooltip: strings.settings,
              icon: SvgIcon(
                UiSvgIcons.menuBars,
                size: 24,
                color: theme.textPrimary,
              ),
              onPressed: () => onSettings(context),
            ),
          ],
          IconButton(
            tooltip: strings.clear,
            icon: SvgIcon(
              UiSvgIcons.trashDelete,
              size: 24,
              color: theme.textPrimary,
            ),
            onPressed: store.clear,
          ),
        ],
      ),
      body: Column(
        children: [
          RequestLogFilterBar(
            search: _search,
            filter: _filter,
            strings: strings,
            onFilterChanged: _onFilterChanged,
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: Listenable.merge([store.entries, _search]),
              builder: (context, _) {
                final entries = store.entries.value;

                return RequestLogEntryList(
                  entries: _visible(entries),
                  isLogEmpty: entries.isEmpty,
                  strings: strings,
                  onOpened: _openDetails,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
