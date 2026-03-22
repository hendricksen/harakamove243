import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../features/notifications/notifications_store.dart';

class NotificationsService {
  NotificationsService._();

  static final NotificationsService instance = NotificationsService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  NotificationsInboxStore? _inbox;

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(settings);

    _initialized = true;
  }

  void attachInbox(NotificationsInboxStore inbox) {
    _inbox = inbox;
  }

  Future<void> notifyNewMission({required String title, required String body}) async {
    await _inbox?.add(title: title, body: body);
    const androidDetails = AndroidNotificationDetails(
      'missions',
      'Missions',
      channelDescription: 'Notifications des nouvelles missions',
      importance: Importance.max,
      priority: Priority.high,
    );

    const details = NotificationDetails(android: androidDetails);
    await _plugin.show(DateTime.now().millisecondsSinceEpoch ~/ 1000, title, body, details);
  }
}
