import 'package:starter/core/notifications/model/push_message.dart';

// Keeps Firebase types out of the domain and UI: tokens are plain strings and messages are PushMessages.
abstract class MessagingDataSource {
  Future<String?> getToken();

  Stream<String> get tokenChanges;

  // Foreground arrivals and taps.
  Stream<PushMessage> get messages;

  // The message that launched the app from a terminated state.
  Future<PushMessage?> getInitialMessage();

  // Needed on iOS and Android 13+.
  Future<void> requestPermission();

  Future<void> subscribeToTopic(String topic);

  Future<void> dispose();
}
