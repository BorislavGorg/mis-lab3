import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Локални нотификации: дневен потсетник за рандом рецептот на денот.
class NotificationService {
  /// Време на дневниот потсетник.
  static const int reminderHour = 12;
  static const int reminderMinute = 0;

  static const int _reminderId = 1;
  static const int _pushId = 2;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'daily_recipe',
      'Рецепт на денот',
      channelDescription: 'Дневен потсетник за рецептот на денот',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  final _plugin = FlutterLocalNotificationsPlugin();

  /// [onTap] се повикува кога корисникот ќе притисне на нотификација.
  Future<void> init({required VoidCallback onTap}) async {
    if (kIsWeb) return; // Закажување не е поддржано на web.

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: (_) => onTap(),
    );

    // Апликацијата била затворена и е отворена преку нотификација.
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) onTap();

    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    await _scheduleDailyReminder();
  }

  Future<void> _scheduleDailyReminder() async {
    tz_data.initializeTimeZones();
    final timezone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezone.identifier));

    await _plugin.zonedSchedule(
      id: _reminderId,
      title: 'Рецепт на денот 🍽️',
      body: 'Отвори ја апликацијата и види што да зготвиш денес!',
      scheduledDate: nextReminder(tz.TZDateTime.now(tz.local)),
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      // Се повторува секој ден во исто време.
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Првиот следен термин за потсетникот: денес, или утре ако веќе поминал.
  @visibleForTesting
  static tz.TZDateTime nextReminder(tz.TZDateTime now) {
    tz.TZDateTime at(int day) => tz.TZDateTime(
      now.location,
      now.year,
      now.month,
      day,
      reminderHour,
      reminderMinute,
    );
    final today = at(now.day);
    return today.isAfter(now) ? today : at(now.day + 1);
  }

  /// Приказ на push порака додека апликацијата е отворена.
  Future<void> show(String? title, String? body) async {
    if (kIsWeb) return;
    await _plugin.show(
      id: _pushId,
      title: title,
      body: body,
      notificationDetails: _details,
    );
  }
}
