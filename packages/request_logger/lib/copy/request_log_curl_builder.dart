import 'dart:convert';

import 'package:request_logger/capture/request_log_value_converter.dart';
import 'package:request_logger/data/request_log_request.dart';

/// Rebuilds a stored request as a bash `curl` command.
///
/// The store holds only redacted data, so hidden values stay placeholders: replace them before running it.
final class RequestLogCurlBuilder {
  const RequestLogCurlBuilder();

  // curl computes both itself; a stale copy would break the replayed request.
  static const _skippedHeaders = {'content-length', 'host'};

  String build(RequestLogRequest request) {
    final headers = request.headers.entries
        .where((header) => !_isSkipped(header.key, request))
        .map((header) => '-H ${_quote('${header.key}: ${header.value}')}');

    return [
      'curl -X ${request.method} ${_quote('${request.uri}')}',
      ...headers,
      ..._body(request),
    ].join(' \\\n  ');
  }

  bool _isSkipped(String header, RequestLogRequest request) {
    final name = header.toLowerCase();

    return _skippedHeaders.contains(name) ||
        (request.isMultipart && name == 'content-type');
  }

  List<String> _body(RequestLogRequest request) {
    final body = request.body;

    if (body == null) {
      return const [];
    }

    if (request.isMultipart && body is Map) {
      return _form(body);
    }

    final isUrlEncoded =
        request.contentType?.contains('x-www-form-urlencoded') ?? false;
    final text = switch (body) {
      String() => body,
      Map() when isUrlEncoded => Uri(
        queryParameters: body.map((key, value) => MapEntry('$key', '$value')),
      ).query,
      _ => jsonEncode(body),
    };

    return ['--data-raw ${_quote(text)}'];
  }

  // Fields go through `--form-string` so a value starting with `@` or `<` is never read as a file.
  List<String> _form(Map<Object?, Object?> body) {
    final fields = body[RequestLogValueConverter.formFieldsKey];
    final files = body[RequestLogValueConverter.formFilesKey];
    final fieldArgs = fields is Map
        ? fields.entries.expand(_fieldArgs)
        : const <String>[];
    final fileArgs = files is List
        ? files.whereType<Map<Object?, Object?>>().map(_fileArg)
        : const <String>[];

    return [...fieldArgs, ...fileArgs];
  }

  static Iterable<String> _fieldArgs(MapEntry<Object?, Object?> field) {
    final value = field.value;
    final items = value is List ? value : [value];

    return items.map((item) => '--form-string ${_quote('${field.key}=$item')}');
  }

  static String _fileArg(Map<Object?, Object?> file) =>
      '-F ${_quote('${file['key']}=@${file['filename'] ?? 'file'}')}';

  static String _quote(String text) => "'${text.replaceAll("'", r"'\''")}'";
}
