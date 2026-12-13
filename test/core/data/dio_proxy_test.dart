import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter/core/data/dio_proxy.dart';
import 'package:starter_test_support/fake_http_client_adapter.dart';

void main() {
  const proxyUrl = 'localhost:8888';

  late IOHttpClientAdapter adapter;
  late Dio dio;

  setUp(() {
    adapter = IOHttpClientAdapter();
    dio = Dio()..httpClientAdapter = adapter;
  });

  test('leaves the adapter untouched when disabled', () {
    dio.useProxy(proxyUrl: proxyUrl, enabled: false);

    expect(adapter.createHttpClient, isNull);
  });

  test('leaves the adapter untouched when the proxy URL is empty', () {
    dio.useProxy(proxyUrl: '', enabled: true);

    expect(adapter.createHttpClient, isNull);
  });

  test('leaves the adapter untouched without the HTTP_PROXY define', () {
    dio.useProxy();

    expect(adapter.createHttpClient, isNull);
  });

  test('installs a proxied HttpClient factory when a URL is set', () {
    dio.useProxy(proxyUrl: proxyUrl, enabled: true);

    final createHttpClient = adapter.createHttpClient;
    expect(createHttpClient, isNotNull);
    expect(createHttpClient!(), isA<HttpClient>());
  });

  test('throws UnsupportedError for a non-IO adapter', () {
    dio.httpClientAdapter = FakeHttpClientAdapter(
      (_) async => jsonBody({'ok': true}),
    );

    expect(
      () => dio.useProxy(proxyUrl: proxyUrl, enabled: true),
      throwsUnsupportedError,
    );
  });
}
