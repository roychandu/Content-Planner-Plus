import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:permission_handler/permission_handler.dart';
import '../models/idea_model.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz_data.initializeTimeZones();
    try {
      final timeZoneName = await FlutterTimezone.getLocalTimezone();

      String cleanTimeZone = timeZoneName.toString();
      if (cleanTimeZone.contains('(') && cleanTimeZone.contains(')')) {
        final startIndex = cleanTimeZone.indexOf('(') + 1;
        final endIndex = cleanTimeZone.indexOf(',');
        if (startIndex > 0 && endIndex > startIndex) {
          cleanTimeZone = cleanTimeZone.substring(startIndex, endIndex).trim();
        }
      }

      tz.setLocalLocation(tz.getLocation(cleanTimeZone));
    } catch (e) {
      debugPrint(
        'NotificationService: Timezone detection failed, falling back to UTC: $e',
      );
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        debugPrint(
          'NotificationService: Notification tapped: ${details.payload}',
        );
      },
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    debugPrint(
      'NotificationService: Local location is set to: ${tz.local.name}',
    );

    await requestPermissions();
    await _checkExactAlarmPermission();
  }

  static Future<void> _checkExactAlarmPermission() async {
    final androidPlugin = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin != null) {
      // In latest versions, we can check if it's allowed
    }
  }

  static Future<void> requestPermissions() async {
    // Request notification permission for Android 13+
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    // Request Exact Alarm permission for Android 12+
    if (await Permission.scheduleExactAlarm.isDenied) {
      await Permission.scheduleExactAlarm.request();
    }

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  static Future<void> scheduleIdeaReminder(Idea idea) async {
    try {
      if (idea.plannedDetails == null) return;

      final scheduleDate = idea.plannedDetails!.scheduleDate;
      final now = DateTime.now();

      debugPrint('NotificationService: Current time: $now');
      debugPrint('NotificationService: Scheduled time: $scheduleDate');

      if (scheduleDate.isBefore(now.add(const Duration(seconds: 5)))) {
        debugPrint(
          'NotificationService: Schedule date is too close or in the past: $scheduleDate',
        );
        return;
      }

      final id = idea.id.hashCode;
      debugPrint(
        'NotificationService: Scheduling reminder - ID: $id, Title: ${idea.title}, Time: $scheduleDate',
      );

      await _notificationsPlugin.zonedSchedule(
        id,
        'Post Reminder: ${idea.title.isNotEmpty ? idea.title : "Content Idea"}',
        'It\'s time to post your content on ${idea.platform ?? "your platform"}!',
        tz.TZDateTime.from(scheduleDate, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'idea_reminders_channel_v4',
            'Important Idea Reminders',
            channelDescription:
                'Time-sensitive notifications for content scheduling',
            importance: Importance.max,
            priority: Priority.high,
            showWhen: true,
            playSound: true,
            enableVibration: true,
            enableLights: true,
            category: AndroidNotificationCategory.reminder,
            visibility: NotificationVisibility.public,
            fullScreenIntent: true,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
            interruptionLevel: InterruptionLevel.timeSensitive,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      debugPrint('NotificationService: Successfully scheduled for ${idea.id}');
    } catch (e, stack) {
      debugPrint('NotificationService: Error scheduling reminder: $e');
      debugPrint('NotificationService: Stack trace: $stack');
    }
  }

  static Future<void> cancelReminder(String ideaId) async {
    await _notificationsPlugin.cancel(ideaId.hashCode);
  }
}

@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse notificationResponse) {
  // Required for background response handling
  debugPrint(
    'Notification tapped in background: ${notificationResponse.payload}',
  );
}
