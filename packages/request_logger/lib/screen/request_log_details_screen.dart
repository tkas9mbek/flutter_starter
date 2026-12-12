import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:request_logger/data/request_log_entry.dart';
import 'package:request_logger/data/request_log_error.dart';
import 'package:request_logger/data/request_log_request.dart';
import 'package:request_logger/data/request_log_response.dart';
import 'package:request_logger/widget/request_log_json_view.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/app_bar/title_app_bar.dart';
import 'package:starter_uikit/widgets/misc/thin_horizontal_divider.dart';
import 'package:starter_uikit/widgets/status/notification_snack_bar.dart';

const _emptyPlaceholder = '—';

/// Details of a single captured HTTP call: a summary header plus `Request`
/// and `Response`/`Error` tabs, each copyable to the clipboard.
class RequestLogDetailsScreen extends StatelessWidget {
  const RequestLogDetailsScreen({required this.entry, super.key});

  final RequestLogEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final textStyles = ThemeProvider.of(context).textStyles;
    final hasError = entry.error != null;

    return DefaultTabController(
      length: 2,
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: theme.background,
          appBar: TitleAppBar(
            title: entry.request.method,
            actions: [
              IconButton(
                icon: Icon(Icons.copy_rounded, color: theme.textPrimary),
                onPressed: () => _copyActiveTab(context),
              ),
            ],
            bottom: TabBar(
              labelColor: theme.accent,
              unselectedLabelColor: theme.textSecondary,
              indicatorColor: theme.accent,
              labelStyle: textStyles.mediumBody14,
              unselectedLabelStyle: textStyles.mediumBody14,
              tabs: [
                const Tab(text: 'Request'),
                Tab(text: hasError ? 'Error' : 'Response'),
              ],
            ),
          ),
          body: Column(
            children: [
              _SummaryHeader(entry: entry),
              const ThinHorizontalDivider(),
              Expanded(
                child: TabBarView(
                  children: [
                    _RequestTab(request: entry.request),
                    if (entry.error case final error?) ...[
                      _ErrorTab(error: error, response: entry.response),
                    ] else ...[
                      _ResponseTab(response: entry.response),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String get _requestText => RequestLogJsonView.prettyPrint({
    'headers': entry.request.headers,
    'params': entry.request.query,
    'body': entry.request.body,
  });

  String get _responseText => switch (entry.error) {
    final error? => RequestLogJsonView.prettyPrint({
      'message': error.message,
      'type': error.type,
      'statusCode': error.statusCode,
      'cause': error.cause,
      'data': entry.response?.body,
    }),
    null => RequestLogJsonView.prettyPrint({
      'headers': entry.response?.headers,
      'data': entry.response?.body,
    }),
  };

  void _copyActiveTab(BuildContext context) {
    final text = DefaultTabController.of(context).index == 0
        ? _requestText
        : _responseText;

    unawaited(Clipboard.setData(ClipboardData(text: text)));
    NotificationSnackBar.show(
      context,
      NotificationSnackBar.success(text: 'Copied to clipboard'),
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({required this.entry});

  final RequestLogEntry entry;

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
                label: 'Status',
                value: status.isEmpty ? _emptyPlaceholder : status,
                valueColor: isFailed ? theme.errorText : theme.successText,
              ),
              if (duration != null) ...[
                _SummaryField(label: 'Duration', value: '$duration ms'),
              ],
              _SummaryField(
                label: 'Time',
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
  const _RequestTab({required this.request});

  final RequestLogRequest request;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Section(label: 'Headers', data: request.headers),
          _Section(label: 'Params', data: request.query),
          _Section(label: 'Body', data: request.body),
        ],
      ),
    );
  }
}

class _ResponseTab extends StatelessWidget {
  const _ResponseTab({required this.response});

  final RequestLogResponse? response;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Section(label: 'Headers', data: response?.headers),
          _Section(label: 'Data', data: response?.body),
        ],
      ),
    );
  }
}

class _ErrorTab extends StatelessWidget {
  const _ErrorTab({required this.error, required this.response});

  final RequestLogError error;
  final RequestLogResponse? response;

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
          _Section(label: 'Type', data: error.type),
          if (error.cause case final cause?) ...[
            _Section(label: 'Cause', data: cause),
          ],
          if (response case final response?) ...[
            _Section(label: 'Data', data: response.body),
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
