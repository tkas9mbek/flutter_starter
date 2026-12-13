// ignore_for_file: prefer_initializing_formals

import 'package:dio/dio.dart';
import 'package:starter_toolkit/data/client/api_client.dart';
import 'package:starter_toolkit/data/client/http_method.dart';

/// Dio-based implementation of [ApiClient].
class DioApiClient implements ApiClient {
  DioApiClient({required Dio dio, required String baseUrl})
    : _dio = dio,
      _baseUrl = baseUrl;

  final Dio _dio;
  final String _baseUrl;

  @override
  String get baseUrl => _baseUrl;

  @override
  Future<T> requestJson<T>({
    required HttpMethod method,
    required String path,
    required T Function(Map<String, dynamic>) fromJson,
    dynamic body,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    void Function(int sent, int total)? onSendProgress,
  }) async {
    final response = await _request(
      method: method,
      path: path,
      body: body,
      queryParameters: queryParameters,
      headers: headers,
      responseType: ResponseType.json,
      onSendProgress: onSendProgress,
    );

    final json = response.data as Map<String, dynamic>;

    return fromJson(json);
  }

  @override
  Future<List<T>> requestJsonList<T>({
    required HttpMethod method,
    required String path,
    required T Function(Map<String, dynamic>) fromJson,
    dynamic body,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    final response = await _request(
      method: method,
      path: path,
      body: body,
      queryParameters: queryParameters,
      headers: headers,
      responseType: ResponseType.json,
    );

    final jsonList = response.data as List<dynamic>;

    return jsonList
        .map((item) => fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> requestVoid({
    required HttpMethod method,
    required String path,
    dynamic body,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    await _request(
      method: method,
      path: path,
      body: body,
      queryParameters: queryParameters,
      headers: headers,
      responseType: ResponseType.json,
    );
  }

  @override
  Future<String> requestPlainText({
    required HttpMethod method,
    required String path,
    dynamic body,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    final response = await _request(
      method: method,
      path: path,
      body: body,
      queryParameters: queryParameters,
      headers: headers,
      responseType: ResponseType.plain,
    );

    return response.data as String;
  }

  @override
  Future<List<int>> requestBytes({
    required HttpMethod method,
    required String path,
    dynamic body,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    final response = await _request(
      method: method,
      path: path,
      body: body,
      queryParameters: queryParameters,
      headers: headers,
      responseType: ResponseType.bytes,
    );

    return response.data as List<int>;
  }

  @override
  Future<Stream<List<int>>> requestStream({
    required HttpMethod method,
    required String path,
    dynamic body,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    final response = await _request(
      method: method,
      path: path,
      body: body,
      queryParameters: queryParameters,
      headers: headers,
      responseType: ResponseType.stream,
    );

    // With ResponseType.stream Dio returns a ResponseBody; the bytes are on its stream.
    return (response.data as ResponseBody).stream;
  }

  Future<Response<dynamic>> _request({
    required HttpMethod method,
    required String path,
    required ResponseType responseType,
    dynamic body,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    ProgressCallback? onSendProgress,
  }) => _dio.request<dynamic>(
    _buildUrl(path),
    data: method == HttpMethod.get ? null : body,
    queryParameters: queryParameters,
    options: Options(
      method: method.name.toUpperCase(),
      headers: headers,
      responseType: responseType,
    ),
    onSendProgress: onSendProgress,
  );

  String _buildUrl(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }

    return '$_baseUrl$path';
  }
}
