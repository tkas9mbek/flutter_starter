import 'dart:async';

import 'package:flutter/material.dart';
import 'package:request_logger/controller/request_logger.dart';
import 'package:request_logger/copy/request_log_curl_builder.dart';
import 'package:request_logger/data/request_log_entry.dart';
import 'package:request_logger/widget/request_log_json_view.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/status/notification_snack_bar.dart';

/// App bar actions of the details screen: copy the call as cURL, or copy the open tab.
///
/// Must sit under the screen's [DefaultTabController] to know which tab is open.
class RequestLogCopyActions extends StatelessWidget {
  const RequestLogCopyActions({
    required this.entry,
    required this.logger,
    super.key,
  });

  final RequestLogEntry entry;
  final RequestLogger logger;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final strings = logger.strings;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: strings.copyCurl,
          icon: Icon(Icons.terminal_rounded, color: theme.textPrimary),
          onPressed: () => unawaited(
            _copy(context, const RequestLogCurlBuilder().build(entry.request)),
          ),
        ),
        IconButton(
          tooltip: strings.copy,
          icon: Icon(Icons.copy_rounded, color: theme.textPrimary),
          onPressed: () => unawaited(_copy(context, _activeTabText(context))),
        ),
      ],
    );
  }

  String _activeTabText(BuildContext context) =>
      DefaultTabController.of(context).index == 0
      ? _requestText
      : _responseText;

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

  Future<void> _copy(BuildContext context, String text) async {
    await logger.clipboard.copy(text);

    if (!context.mounted) {
      return;
    }

    NotificationSnackBar.show(
      context,
      NotificationSnackBar.success(text: logger.strings.copied),
    );
  }
}
