import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:request_logger/controller/request_logger.dart';
import 'package:request_logger/copy/request_log_curl_builder.dart';
import 'package:request_logger/data/request_log_request.dart';
import 'package:request_logger/interceptor/log_redaction.dart';
import 'package:starter_test_support/fake_http_client_adapter.dart';

void main() {
  const builder = RequestLogCurlBuilder();

  test('builds the method, quoted URL and headers', () {
    final curl = builder.build(
      RequestLogRequest(
        method: 'GET',
        uri: Uri.parse('https://api.test/tasks?page=2'),
        headers: const {'accept': 'application/json'},
      ),
    );

    expect(
      curl,
      "curl -X GET 'https://api.test/tasks?page=2' \\\n"
      "  -H 'accept: application/json'",
    );
  });

  test('escapes single quotes in headers and body', () {
    final curl = builder.build(
      RequestLogRequest(
        method: 'POST',
        uri: Uri.parse('https://api.test/notes'),
        headers: const {'x-note': "it's"},
        body: "Bob's note",
      ),
    );

    expect(curl, contains(r"-H 'x-note: it'\''s'"));
    expect(curl, contains(r"--data-raw 'Bob'\''s note'"));
  });

  test('encodes a map body as JSON', () {
    final curl = builder.build(
      RequestLogRequest(
        method: 'POST',
        uri: Uri.parse('https://api.test/tasks'),
        body: const {'title': 'Buy milk'},
      ),
    );

    expect(curl, contains(''' --data-raw '{"title":"Buy milk"}\''''));
  });

  test('skips content-length and host in any case', () {
    final curl = builder.build(
      RequestLogRequest(
        method: 'GET',
        uri: Uri.parse('https://api.test/tasks'),
        headers: const {'Content-Length': '12', 'Host': 'api.test', 'a': 'b'},
      ),
    );

    expect(curl, isNot(contains('Content-Length')));
    expect(curl, isNot(contains('Host')));
    expect(curl, contains("-H 'a: b'"));
  });

  test('sends multipart fields with --form-string and files with -F', () {
    final curl = builder.build(
      RequestLogRequest(
        method: 'POST',
        uri: Uri.parse('https://api.test/upload'),
        contentType: 'multipart/form-data; boundary=x',
        headers: const {'content-type': 'multipart/form-data; boundary=x'},
        body: const {
          'fields': {
            'name': '@/etc/passwd',
            'tags': ['a', 'b'],
          },
          'files': [
            {'key': 'avatar', 'filename': 'me.png'},
          ],
        },
      ),
    );

    expect(curl, contains("--form-string 'name=@/etc/passwd'"));
    expect(curl, contains("--form-string 'tags=a'"));
    expect(curl, contains("--form-string 'tags=b'"));
    expect(curl, contains("-F 'avatar=@me.png'"));
    expect(curl, isNot(contains('content-type')));
  });

  test('keeps redacted placeholders and never the secret', () async {
    final logger = RequestLogger();
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = FakeHttpClientAdapter((_) async => jsonBody({}))
      ..interceptors.add(logger.interceptor);

    await dio.post<dynamic>(
      '/login',
      data: {'phone': '555', 'password': 's3cret'},
      options: Options(headers: {'Authorization': 'Bearer t0ken'}),
    );

    final curl = builder.build(logger.store.entries.value.single.request);

    expect(curl, isNot(contains('s3cret')));
    expect(curl, isNot(contains('t0ken')));
    expect(curl, contains('"password":"${LogRedaction.hiddenValue}"'));
    expect(curl, contains(LogRedaction.hiddenValue));
    expect(curl, contains('"phone":"555"'));
  });
}
