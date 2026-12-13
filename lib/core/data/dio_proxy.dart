// The proxy is a build-time debug switch (`--dart-define=HTTP_PROXY=host:port`), not app configuration.
// ignore_for_file: do_not_use_environment

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';

// Flutter's `kDebugMode` reads the same constants; `package:flutter` is not allowed in the data layer.
const _isDebugBuild =
    !bool.fromEnvironment('dart.vm.product') &&
    !bool.fromEnvironment('dart.vm.profile');

extension DioProxy on Dio {
  void useProxy({
    String proxyUrl = const String.fromEnvironment('HTTP_PROXY'),
    bool enabled = _isDebugBuild,
  }) {
    if (!enabled || proxyUrl.isEmpty) {
      return;
    }

    final adapter = httpClientAdapter;
    if (adapter is! IOHttpClientAdapter) {
      throw UnsupportedError('Cannot use a proxy with ${adapter.runtimeType}');
    }

    adapter.createHttpClient = () => HttpClient()
      // A short idle timeout keeps pooled CONNECT tunnels from stranding queued HTTPS requests.
      ..idleTimeout = const Duration(seconds: 3)
      ..findProxy = ((_) => 'PROXY $proxyUrl')
      // The proxy re-signs TLS with its own CA, so certificates are trusted only on this debug-only path.
      ..badCertificateCallback = ((_, _, _) => true);
  }
}
