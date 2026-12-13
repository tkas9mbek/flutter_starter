// expect_lint: no_flutter_in_data_domain
import 'package:flutter/foundation.dart';
// Good: pure Dart packages are fine in data/.
import 'package:dio/dio.dart';

// expect_lint: no_flutter_in_data_domain
export 'package:flutter_bloc/flutter_bloc.dart';

class TaskApi {
  const TaskApi(this.dio);

  final Dio dio;
}
