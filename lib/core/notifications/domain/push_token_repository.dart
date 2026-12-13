import 'dart:async';
import 'dart:developer';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:starter/core/global/storage_keys.dart';
import 'package:starter/core/notifications/domain/messaging_data_source.dart';
import 'package:starter/core/notifications/domain/push_token_data_source.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/data/repository_executor/repository_executor.dart';

// Posts the token only when it differs from the last one sent (kept in secure storage), and again on every rotation.
class PushTokenRepository {
  PushTokenRepository(
    this._repositoryExecutor,
    this._messagingDataSource,
    this._pushTokenDataSource,
    this._secureStorage,
  ) {
    _tokenSubscription = _messagingDataSource.tokenChanges.listen(
      (token) => unawaited(_postSafely(token)),
    );
  }

  final RepositoryExecutor _repositoryExecutor;
  final MessagingDataSource _messagingDataSource;
  final PushTokenDataSource _pushTokenDataSource;
  final FlutterSecureStorage _secureStorage;
  StreamSubscription<String>? _tokenSubscription;

  // Call after the user authenticates.
  Future<void> postCurrentToken() => _runSafely(() async {
    final token = await _messagingDataSource.getToken();

    if (token == null) {
      return;
    }

    await _postIfChanged(token);
  });

  Future<void> dispose() async {
    await _tokenSubscription?.cancel();
  }

  Future<void> _postSafely(String token) =>
      _runSafely(() => _postIfChanged(token));

  Future<void> _postIfChanged(String token) async {
    final lastToken = await _secureStorage.read(
      key: SecureStorageKeys.lastPushToken,
    );

    if (lastToken == token) {
      return;
    }

    await _pushTokenDataSource.postPushToken(token);

    await _secureStorage.write(
      key: SecureStorageKeys.lastPushToken,
      value: token,
    );
  }

  // Every caller is fire-and-forget, so a failure is logged here instead of escaping as an unhandled error.
  Future<void> _runSafely(Future<void> Function() operation) async {
    try {
      await _repositoryExecutor.execute(operation);
    } on AppException catch (e) {
      log('Push token post failed: ${e.name}', name: 'PushTokenRepository');
    }
  }
}
