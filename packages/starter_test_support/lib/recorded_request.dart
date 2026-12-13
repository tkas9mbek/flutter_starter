import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:starter_toolkit/data/client/http_method.dart';

/// One request `MockJsonApi` received: [path] is relative to its base URL,
/// [body] is the JSON that went over the wire.
class RecordedRequest {
  const RecordedRequest({
    required this.method,
    required this.path,
    this.query = const {},
    this.body,
  });

  /// Reads [options] as sent through a client whose base URL is [baseUrl].
  factory RecordedRequest.fromOptions(
    RequestOptions options, {
    required String baseUrl,
  }) => RecordedRequest(
    method: HttpMethod.values.byName(options.method.toLowerCase()),
    path: options.path.startsWith(baseUrl)
        ? options.path.substring(baseUrl.length)
        : options.path,
    query: Map.of(options.queryParameters),
    body: _wireJson(options.data),
  );

  final HttpMethod method;
  final String path;
  final Map<String, dynamic> query;
  final Object? body;

  @override
  String toString() =>
      'RecordedRequest(${method.name.toUpperCase()} $path, '
      'query: $query, body: $body)';
}

// Bodies may be models; the wire form lets tests compare plain maps.
Object? _wireJson(Object? data) => switch (data) {
  null || String() || FormData() || Stream() => data,
  _ => jsonDecode(jsonEncode(data)),
};
