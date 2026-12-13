import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:request_logger/capture/request_log_body_normalizer.dart';
import 'package:request_logger/controller/request_log_navigation.dart';
import 'package:request_logger/copy/request_log_clipboard.dart';
import 'package:request_logger/copy/system_request_log_clipboard.dart';
import 'package:request_logger/gate/request_log_gate.dart';
import 'package:request_logger/interceptor/dio_log_interceptor.dart';
import 'package:request_logger/interceptor/log_redaction.dart';
import 'package:request_logger/overlay/request_logger_overlay.dart';
import 'package:request_logger/store/in_memory_request_log_store.dart';
import 'package:request_logger/store/request_log_store.dart';
import 'package:request_logger/strings/request_logger_strings.dart';

/// One request log: the interceptor that fills it and the store the screens read.
final class RequestLogger {
  factory RequestLogger({
    RequestLogGate gate = const RequestLogGate.always(),
    RequestLogBodyNormalizer normalizer = const RequestLogBodyNormalizer(),
    RequestLoggerStrings strings = const RequestLoggerStrings(),
    RequestLogClipboard clipboard = const SystemRequestLogClipboard(),
    LogRedaction? redaction,
    RequestLogStore? store,
    void Function(BuildContext context)? onSettings,
  }) {
    final resolvedStore = store ?? InMemoryRequestLogStore();

    return RequestLogger._(
      store: resolvedStore,
      strings: strings,
      clipboard: clipboard,
      interceptor: DioLogInterceptor(
        store: resolvedStore,
        gate: gate,
        normalizer: normalizer,
        redaction: redaction ?? LogRedaction.standard(),
      ),
      onSettings: onSettings,
    );
  }

  RequestLogger._({
    required this.store,
    required this.strings,
    required this.clipboard,
    required this.interceptor,
    required this.onSettings,
  });

  /// Behind [dioInterceptor] and the screens' default store, so a host wiring only those sees one log.
  static final instance = RequestLogger();

  final RequestLogStore store;
  final RequestLoggerStrings strings;

  /// Where the details screen copies text and cURL commands.
  final RequestLogClipboard clipboard;

  /// Add it to Dio after every other interceptor.
  final DioLogInterceptor interceptor;

  /// Opens the host's settings from the log's top bar, with a context under the host's Navigator; null hides it.
  /// Settable, so a host that only uses [instance] wires it at startup.
  void Function(BuildContext context)? onSettings;

  /// The floating pill that opens this log from any screen.
  late final overlay = RequestLoggerOverlay(this);

  /// Which list is open, shared by the fixed and the floating pill so either one closes it.
  late final navigation = RequestLogNavigation(this);

  /// Always the same interceptor: one attempt tracker keeps entry ids unique across Dio clients.
  static Interceptor dioInterceptor() => instance.interceptor;
}
