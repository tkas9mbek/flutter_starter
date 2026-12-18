import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:starter/core/di/app_module.dart';
import 'package:starter/core/di/mock_or_prod.dart';
import 'package:starter/core/global/firebase_config.dart';
import 'package:starter/core/global/global_variables.dart';
import 'package:starter/core/notifications/data/api_push_token_data_source.dart';
import 'package:starter/core/notifications/data/firebase_messaging_data_source.dart';
import 'package:starter/core/notifications/data/mock/mock_messaging_data_source.dart';
import 'package:starter/core/notifications/data/mock/mock_push_token_data_source.dart';
import 'package:starter/core/notifications/domain/messaging_data_source.dart';
import 'package:starter/core/notifications/domain/push_navigation_resolver.dart';
import 'package:starter/core/notifications/domain/push_notification_repository.dart';
import 'package:starter/core/notifications/domain/push_token_data_source.dart';
import 'package:starter/core/notifications/domain/push_token_repository.dart';
import 'package:starter_toolkit/data/client/api_client.dart';
import 'package:starter_toolkit/data/repository_executor/raw_repository_executor.dart';
import 'package:starter_toolkit/data/repository_executor/repository_executor_extensions.dart';

class NotificationsModule extends AppModule {
  @override
  bool get requiresReconfiguration => true;

  @override
  List<Unregister> get unregisterCallbacks => [
    sl.unregisterIfRegistered<PushTokenRepository>,
    sl.unregisterIfRegistered<PushNotificationRepository>,
    sl.unregisterIfRegistered<PushTokenDataSource>,
    sl.unregisterIfRegistered<MessagingDataSource>,
    sl.unregisterIfRegistered<PushNavigationResolver>,
  ];

  @override
  void register() {
    sl
      ..registerSingleton<PushNavigationResolver>(
        PushNavigationResolver.new,
        lazy: true,
      )
      ..registerSingleton<MessagingDataSource>(
        () {
          // Firebase path is an example — see FirebaseConfig.
          if (useMock || !FirebaseConfig.enabled) {
            return const MockMessagingDataSource();
          }

          return FirebaseMessagingDataSource(FirebaseMessaging.instance);
        },
        lazy: true,
        dispose: (dataSource) => dataSource.dispose(),
      )
      ..registerSingleton<PushTokenDataSource>(
        mockOrProd(
          mock: () => const MockPushTokenDataSource(),
          prod: () => ApiPushTokenDataSource(sl<ApiClient>()),
        ),
        lazy: true,
      )
      ..registerSingleton<PushNotificationRepository>(
        () => PushNotificationRepository(
          const RawRepositoryExecutor().withErrorHandling(),
          sl<MessagingDataSource>(),
        ),
        lazy: true,
      )
      ..registerSingleton<PushTokenRepository>(
        () => PushTokenRepository(
          const RawRepositoryExecutor().withErrorHandling().withRetry(
            maxAttempts: 3,
            retryDelay: const Duration(seconds: 2),
          ),
          sl<MessagingDataSource>(),
          sl<PushTokenDataSource>(),
          sl<FlutterSecureStorage>(),
        ),
        lazy: true,
        dispose: (repo) => repo.dispose(),
      );
  }
}
