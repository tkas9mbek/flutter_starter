import 'package:request_logger/data/request_log_entry.dart';

/// The status filter of the request list.
enum RequestLogFilter {
  all,
  success,
  failed,
  pending;

  bool accepts(RequestLogEntry entry) => switch (this) {
    all => true,
    success => !entry.status.isPending && !entry.status.isFailure,
    failed => entry.status.isFailure,
    pending => entry.status.isPending,
  };
}
