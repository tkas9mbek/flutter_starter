import 'package:starter/core/notifications/domain/messaging_data_source.dart';
import 'package:starter/core/notifications/model/push_message.dart';
import 'package:starter_toolkit/data/repository_executor/repository_executor.dart';

// Receive side only; PushTokenRepository registers the token.
class PushNotificationRepository {
  const PushNotificationRepository(
    this._repositoryExecutor,
    this._messagingDataSource,
  );

  final RepositoryExecutor _repositoryExecutor;
  final MessagingDataSource _messagingDataSource;

  // Foreground arrivals and taps; filter on PushMessage.wasOpened to react only to taps.
  Stream<PushMessage> get messages => _messagingDataSource.messages;

  Future<PushMessage?> getInitialMessage() =>
      _repositoryExecutor.execute(_messagingDataSource.getInitialMessage);

  Future<void> requestPermission() =>
      _repositoryExecutor.execute(_messagingDataSource.requestPermission);
}
