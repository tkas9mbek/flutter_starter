import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:starter/core/global/firebase_config.dart';
import 'package:starter/core/global/global_variables.dart';
import 'package:starter/core/notifications/domain/push_navigation_resolver.dart';
import 'package:starter/core/notifications/model/push_message.dart';

final FlutterLocalNotificationsPlugin _localNotifications =
    FlutterLocalNotificationsPlugin();

const AndroidNotificationChannel _channel = AndroidNotificationChannel(
  'high_importance_channel',
  'High importance notifications',
  description: 'Used for important foreground notifications.',
  importance: Importance.max,
);

Future<void>? _initialization;

// The OS renders notification messages itself; this entry point exists so data-only payloads can be handled later.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async =>
    WidgetsFlutterBinding.ensureInitialized();

// Idempotent: overlapping calls share one setup.
Future<void> initializeNotifications() {
  // Firebase path is an example — see FirebaseConfig.
  if (!FirebaseConfig.enabled) {
    return Future.value();
  }

  return _initialization ??= _initialize();
}

Future<void> _initialize() async {
  const initializationSettings = InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    iOS: DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    ),
  );

  await _localNotifications.initialize(
    settings: initializationSettings,
    onDidReceiveNotificationResponse: _onLocalNotificationTapped,
  );

  await _localNotifications
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(_channel);

  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  FirebaseMessaging.onMessage.listen(showFlutterNotification);
}

// Android: FCM shows nothing in the foreground, so a local notification does; iOS uses the options set above.
Future<void> showFlutterNotification(RemoteMessage message) async {
  final notification = message.notification;

  if (notification == null || defaultTargetPlatform != TargetPlatform.android) {
    return;
  }

  await _localNotifications.show(
    id: notification.hashCode,
    title: notification.title,
    body: notification.body,
    notificationDetails: NotificationDetails(
      android: AndroidNotificationDetails(
        _channel.id,
        _channel.name,
        channelDescription: _channel.description,
        importance: Importance.max,
        priority: Priority.high,
      ),
    ),
    payload: jsonEncode(message.data),
  );
}

void _onLocalNotificationTapped(NotificationResponse response) {
  final payload = response.payload;

  if (payload == null || payload.isEmpty) {
    return;
  }

  final data = jsonDecode(payload) as Map<String, dynamic>;

  if (getIt.isRegistered<PushNavigationResolver>()) {
    getIt<PushNavigationResolver>().resolve(
      PushMessage(data: data, wasOpened: true),
    );
  }
}
