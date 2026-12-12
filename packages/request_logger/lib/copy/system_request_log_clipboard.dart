import 'package:flutter/services.dart';
import 'package:request_logger/copy/request_log_clipboard.dart';

/// Copies to the platform clipboard.
final class SystemRequestLogClipboard implements RequestLogClipboard {
  const SystemRequestLogClipboard();

  @override
  Future<void> copy(String text) =>
      Clipboard.setData(ClipboardData(text: text));
}
