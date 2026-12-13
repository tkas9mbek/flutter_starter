import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:request_logger/controller/request_logger.dart';
import 'package:request_logger/data/request_log_entry.dart';
import 'package:request_logger/data/request_log_error.dart';
import 'package:request_logger/data/request_log_request.dart';
import 'package:request_logger/data/request_log_response.dart';
import 'package:request_logger/strings/request_logger_strings.dart';
import 'package:request_logger/widget/request_log_copy_actions.dart';
import 'package:request_logger/widget/request_log_json_view.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/app_bar/title_app_bar.dart';
import 'package:starter_uikit/widgets/misc/thin_horizontal_divider.dart';

const _emptyPlaceholder = '—';

/// Details of a single captured HTTP call: a summary header plus `Request`
/// and `Response`/`Error` tabs, each copyable to the clipboard, and the call as cURL.
class RequestLogDetailsScreen extends StatelessWidget {
  /// [logger] defaults to the one behind [RequestLogger.dioInterceptor]; it supplies strings and the clipboard.
  const RequestLogDetailsScreen({required this.entry, this.logger, super.key});

  /// The call to show; the screen follows its latest copy in the store, so a pending call updates in place.
  final RequestLogEntry entry;
  final RequestLogger? logger;

  @override
  Widget build(BuildContext context) {
    final logger = this.logger ?? RequestLogger.instance;

    return ValueListenableBuilder(
      valueListenable: logger.store.entries,
      builder: (context, _, _) => _RequestLogDetailsView(
        entry: logger.store.find(entry.id) ?? entry,
        logger: logger,
      ),
    );
  }
}

class _RequestLogDetailsView extends StatelessWidget {
  const _RequestLogDetailsView({required this.entry, required this.logger});

  final RequestLogEntry entry;
  final RequestLogger logger;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final textStyles = ThemeProvider.of(context).textStyles;
    final strings = logger.strings;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: theme.background,
        appBar: TitleAppBar(
          title: entry.request.method,
          actions: [RequestLogCopyActions(entry: entry, logger: logger)],
          bottom: TabBar(
            labelColor: theme.accent,
            unselectedLabelColor: theme.textSecondary,
            indicatorColor: theme.accent,
            labelStyle: textStyles.mediumBody14,
            unselectedLabelStyle: textStyles.mediumBody14,
            tabs: [
              Tab(text: strings.requestTab),
              Tab(
                text: entry.error != null
                    ? strings.errorTab
                    : strings.responseTab,
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            _SummaryHeader(entry: entry, strings: strings),
            const ThinHorizontalDivider(),
            Expanded(
              child: TabBarView(
                children: [
                  _RequestTab(request: entry.request, strings: strings),
                  if (entry.error case final error?) ...[
                    _ErrorTab(
                      error: error,
                      response: entry.response,
                      strings: strings,
                    ),
                  ] else ...[
                    _ResponseTab(response: entry.response, strings: strings),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({required this.entry, required this.strings});

  final RequestLogEntry entry;
  final RequestLoggerStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final textStyles = ThemeProvider.of(context).textStyles;
    final error = entry.error;
    final statusCode = entry.statusCode;
    final statusMessage = entry.response?.statusMessage;
    final duration = entry.duration?.inMilliseconds;
    final isFailed = error != null || entry.status.isFailure;
    final status = [
      if (statusCode != null) ...[
        '$statusCode',
      ] else if (error?.type case final type?) ...[
        type,
      ],
      if (statusMessage != null && statusMessage.isNotEmpty) ...[statusMessage],
    ].join(' ');

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(entry.request.uri.toString(), style: textStyles.regularBody13),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              _SummaryField(
                label: strings.status,
                value: status.isEmpty ? _emptyPlaceholder : status,
                valueColor: isFailed ? theme.errorText : theme.successText,
              ),
              if (duration != null) ...[
                _SummaryField(label: strings.duration, value: '$duration ms'),
              ],
              _SummaryField(
                label: strings.time,
                value: DateFormat('HH:mm:ss.SSS').format(entry.startedAt),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryField extends StatelessWidget {
  const _SummaryField({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final textStyles = ThemeProvider.of(context).textStyles;

    return RichText(
      text: TextSpan(
        text: '$label: ',
        style: textStyles.regularBody12.copyWith(color: theme.textSecondary),
        children: [
          TextSpan(
            text: value,
            style: textStyles.mediumBody12.copyWith(
              color: valueColor ?? theme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestTab extends StatelessWidget {
  const _RequestTab({required this.request, required this.strings});

  final RequestLogRequest request;
  final RequestLoggerStrings strings;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Section(label: strings.headers, data: request.headers),
          _Section(label: strings.params, data: request.query),
          _Section(label: strings.body, data: request.body),
        ],
      ),
    );
  }
}

class _ResponseTab extends StatelessWidget {
  const _ResponseTab({required this.response, required this.strings});

  final RequestLogResponse? response;
  final RequestLoggerStrings strings;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Section(label: strings.headers, data: response?.headers),
          _Section(label: strings.data, data: response?.body),
        ],
      ),
    );
  }
}

class _ErrorTab extends StatelessWidget {
  const _ErrorTab({
    required this.error,
    required this.response,
    required this.strings,
  });

  final RequestLogError error;
  final RequestLogResponse? response;
  final RequestLoggerStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final textStyles = ThemeProvider.of(context).textStyles;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            error.message ?? _emptyPlaceholder,
            style: textStyles.mediumBody14.copyWith(color: theme.errorText),
          ),
          const SizedBox(height: 16),
          _Section(label: strings.errorType, data: error.type),
          if (error.cause case final cause?) ...[
            _Section(label: strings.cause, data: cause),
          ],
          if (response case final response?) ...[
            _Section(label: strings.data, data: response.body),
          ],
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.label, required this.data});

  final String label;
  final dynamic data;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final textStyles = ThemeProvider.of(context).textStyles;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textStyles.mediumBody13.copyWith(color: theme.textSecondary),
          ),
          const SizedBox(height: 4),
          RequestLogJsonView(data: data),
        ],
      ),
    );
  }
}
