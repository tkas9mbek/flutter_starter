import 'package:request_logger/data/request_log_filter.dart';

/// Every text the logger UI shows; English defaults, a host passes its own through `RequestLogger(strings:)`.
final class RequestLoggerStrings {
  const RequestLoggerStrings({
    this.title = 'Requests',
    this.emptyList = 'No requests logged yet',
    this.emptySearch = 'Nothing matches the search',
    this.searchHint = 'Search by URL, method or status code',
    this.clear = 'Clear',
    this.settings = 'Settings',
    this.copy = 'Copy',
    this.copyCurl = 'Copy cURL',
    this.copied = 'Copied to clipboard',
    this.openLog = 'Open the request log',
    this.closeLog = 'Close the request log',
    this.requestTab = 'Request',
    this.responseTab = 'Response',
    this.errorTab = 'Error',
    this.status = 'Status',
    this.duration = 'Duration',
    this.time = 'Time',
    this.headers = 'Headers',
    this.params = 'Params',
    this.body = 'Body',
    this.data = 'Data',
    this.errorType = 'Type',
    this.cause = 'Cause',
    this.filterLabels = _filterLabels,
  });

  final String title;

  /// Shown when nothing was captured; [emptySearch] when the search or filter hides every entry.
  final String emptyList;
  final String emptySearch;
  final String searchHint;
  final String clear;

  /// Tooltip of the top-bar action shown when the host passes `RequestLogger.onSettings`.
  final String settings;

  /// Copies the open details tab.
  final String copy;
  final String copyCurl;
  final String copied;

  /// The screen-reader labels of `RequestLoggerButton` and the overlay pill.
  final String openLog;

  /// The pills' screen-reader label while the log is on screen.
  final String closeLog;
  final String requestTab;
  final String responseTab;
  final String errorTab;
  final String status;
  final String duration;
  final String time;
  final String headers;
  final String params;
  final String body;
  final String data;
  final String errorType;
  final String cause;
  final Map<RequestLogFilter, String> filterLabels;

  /// A partial override map falls back to the enum name rather than an empty label.
  String filterLabel(RequestLogFilter filter) =>
      filterLabels[filter] ?? filter.name;
}

const _filterLabels = {
  RequestLogFilter.all: 'All',
  RequestLogFilter.success: 'Success',
  RequestLogFilter.failed: 'Failed',
  RequestLogFilter.pending: 'Pending',
};
