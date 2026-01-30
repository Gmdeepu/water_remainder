import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/foundation.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const String channelId = 'water_reminder_channel';
  static const String channelName = 'Water Reminder';
  static const String channelDescription = 'Channel for water drinking reminders';

  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;

    tz.initializeTimeZones();
    try {
     
      tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
    } catch (e) {
      if (kDebugMode) {
        print('Error setting timezone: $e');
      }
    }

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );

    final InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );

    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: onDidReceiveNotificationResponse,
    );

    if (Platform.isAndroid) {
      final androidImplementation = flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      if (androidImplementation != null) {
      
        await androidImplementation.requestNotificationsPermission();
        
       
        await androidImplementation.requestExactAlarmsPermission();
      }
    }

    _isInitialized = true;
  }

  void onDidReceiveNotificationResponse(
      NotificationResponse notificationResponse) async {
   
  }


  Future<void> showInstantNotification() async {
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
      enableVibration: true,
      playSound: true,
    );

    const NotificationDetails notificationDetails =
        NotificationDetails(android: androidNotificationDetails);

    await flutterLocalNotificationsPlugin.show(
      id: 999,
      title: ' Water kudinga!',
      body: 'Stay Hydrated. (Instant Test)',
      notificationDetails: notificationDetails,
    );
  }


  Future<void> scheduleAutoReminders() async {
    await cancelAutoReminders();

    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
      enableVibration: true,
      playSound: true,
    );

    const NotificationDetails notificationDetails =
        NotificationDetails(android: androidNotificationDetails);

    final now = tz.TZDateTime.now(tz.local);

    for (int i = 0; i < 24; i += 2) {
    
      tz.TZDateTime scheduledDate =
          tz.TZDateTime(tz.local, now.year, now.month, now.day, i, 0);

     
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      await flutterLocalNotificationsPlugin.zonedSchedule(
        id: i,
        title: '💧 Water kudinga!',
        body: 'Stay Hydrated!',
        scheduledDate: scheduledDate,
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }


  Future<void> scheduleCustomReminder(DateTime scheduledTime) async {
    final now = tz.TZDateTime.now(tz.local);
    
  
    tz.TZDateTime tzScheduledTime =
        tz.TZDateTime.from(scheduledTime, tz.local);

    if (tzScheduledTime.isBefore(now)) {

      if (scheduledTime.year == now.year && 
          scheduledTime.month == now.month && 
          scheduledTime.day == now.day) {
            
             tzScheduledTime = tzScheduledTime.add(const Duration(days: 1));
             if (kDebugMode) {
               print("Time passed for today. Scheduled for tomorrow: $tzScheduledTime");
             }
      } else {
       
         if (kDebugMode) {
           print("Cannot schedule reminder in the past: $tzScheduledTime");
         }
         return;
      }
    }

   
    int id = (scheduledTime.millisecondsSinceEpoch ~/ 1000).abs();
    if (id < 100) id += 1000;

    try {
      await flutterLocalNotificationsPlugin.zonedSchedule(
        id: id,
        title: '💧 Water kudinga!',
        body: 'Stay Hydrated! (Custom)',
        scheduledDate: tzScheduledTime,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            channelName,
            channelDescription: channelDescription,
            importance: Importance.max,
            priority: Priority.high,
            enableVibration: true,
            playSound: true,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
      if (kDebugMode) {
        print("Scheduled custom reminder at $tzScheduledTime with ID $id");
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error scheduling custom reminder: $e");
      }
    }
  }

  Future<void> cancelAutoReminders() async {
    for (int i = 0; i < 24; i += 2) {
      await cancelReminder(i);
    }
  }

  Future<void> cancelReminder(int id) async {
    await flutterLocalNotificationsPlugin.cancel(id: id);
  }

  Future<void> cancelAll() async {
    await flutterLocalNotificationsPlugin.cancelAll();
  }

  Future<List<PendingNotificationRequest>> getPendingReminders() async {
    return await flutterLocalNotificationsPlugin.pendingNotificationRequests();
  }
}
