import 'dart:async';

import 'package:dio/dio.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/data/repository_executor/repository_executor_decorator.dart';
import 'package:starter_toolkit/utils/crash/crash_reporter.dart';

/// Normalizes any thrown error into an [AppException].
/// Must sit innermost (closest to the raw executor) so outer decorators such as retry see normalized errors.
class ErrorHandlingExecutor extends RepositoryExecutorDecorator {
  const ErrorHandlingExecutor(super.wrapped, {this.rethrowUnexpected});

  /// Whether an error that is neither a [DioException] nor an [AppException] is rethrown as is; null means debug
  /// builds only. Otherwise it is reported to [crashReporter] and thrown as [UnknownException].
  final bool? rethrowUnexpected;

  @override
  Future<T> execute<T>(Future<T> Function() function) async {
    try {
      return await wrapped.execute(function);
    } on DioException catch (e) {
      if (e.error is AppException) {
        throw e.error! as AppException;
      }

      throw AppException.fromDioResponse(
        statusCode: e.response?.statusCode,
        response: e.response,
      );
    } on AppException {
      rethrow;
    } catch (error, stackTrace) {
      if (rethrowUnexpected ?? _isDebugBuild) {
        rethrow;
      }

      unawaited(
        crashReporter.recordError(
          error,
          stackTrace,
          reason: 'Unexpected error in a repository call',
        ),
      );

      throw UnknownException(error: error, stackTrace: stackTrace);
    }
  }

  static bool get _isDebugBuild {
    var isDebugBuild = false;
    assert(() {
      isDebugBuild = true;

      return true;
    }());

    return isDebugBuild;
  }
}
