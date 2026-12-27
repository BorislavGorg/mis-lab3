import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'notification_service.dart';

/// Push нотификации преку Firebase Cloud Messaging.
class PushService {
  final NotificationService _notifications;

  PushService(this._notifications);

  Future<void> init({required VoidCallback onTap}) async {
    try {
      // На Android конфигурацијата се чита од google-services.json.
      await Firebase.initializeApp();
    } catch (e) {
      debugPrint('Firebase не е конфигуриран: $e');
      return;
    }

    final messaging = FirebaseMessaging.instance;

    // Идентификатор на уредот, за тест порака од Firebase конзолата.
    messaging.onRegistered.listen((id) => debugPrint('FCM ID: $id'));

    // Во позадина пораката ја прикажува системот, а додека апликацијата
    // е отворена ја прикажуваме како локална нотификација.
    FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      if (notification != null) {
        _notifications.show(notification.title, notification.body);
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((_) => onTap());
    if (await messaging.getInitialMessage() != null) onTap();

    await messaging.requestPermission();
    await messaging.register();
  }
}
