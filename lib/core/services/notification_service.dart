import "package:flutter_local_notifications/flutter_local_notifications.dart";
import "package:timezone/data/latest.dart" as tz;
import "package:timezone/timezone.dart" as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings("@mipmap/ic_launcher");
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings();

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    // Etiketli (named) parametreler kullanildi
    await _notificationsPlugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse details) {},
    );
  }

  Future<void> scheduleNotification(
    String id,
    String title,
    String body,
    DateTime date,
  ) async {
    final scheduledDate = date.subtract(const Duration(days: 3));
    final finalDate = scheduledDate.isBefore(DateTime.now())
        ? DateTime.now().add(const Duration(seconds: 10))
        : scheduledDate;

    // Tum zorunlu etiketler (id, title, scheduledDate vb.) eklendi
    await _notificationsPlugin.zonedSchedule(
      id: id.hashCode,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(finalDate, tz.local),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          "freshtrack_channel",
          "Urun Hatirlatici",
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }
}
