// ignore_for_file: no_raw_http_calls — proves a reason after the rule name keeps the file-level ignore working

import 'package:dio/dio.dart';

class IgnoredTaskLoader {
  const IgnoredTaskLoader(this._dio);

  final Dio _dio;

  Future<void> load() => _dio.get<void>('/a');
}
