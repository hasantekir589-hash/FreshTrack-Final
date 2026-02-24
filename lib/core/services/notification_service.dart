import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initNotification() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await _notificationsPlugin.initialize(initializationSettings);

    // --- KRİTİK: SİSTEMİ İZNE ZORLA ---
    final androidImplementation = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    // 1. Android 13+ Bildirim İzni
    await androidImplementation?.requestNotificationsPermission();

    // 2. Tam Zamanlı Alarm İzni (Bu komut listede görünmeni sağlar)
    await androidImplementation?.requestExactAlarmsPermission();
  }

  // Anlık Bildirim
  Future<void> showNotification({
    int id = 0,
    String? title,
    String? body,
  }) async {
    await _notificationsPlugin.show(
      id,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'freshtrack_main',
          'Genel Uyarılar',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }

  // Planlanmış Bildirim (Garantili Matematik)
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    final now = DateTime.now();
    final delay = scheduledDate.difference(now);
    if (delay.isNegative) return;

    final tz.TZDateTime scheduledTZDate = tz.TZDateTime.now(
      tz.local,
    ).add(delay);

    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduledTZDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'freshtrack_alerts',
          'Tazelik Uyarıları',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }
}
