import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ReminderService {
  static final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  
  static Future<void> initialize() async {
    tz.initializeTimeZones();
    
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );
    
    await _notifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification tap
      },
    );
    
    // Request notification permissions for Android 13+
    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }
  
  static Future<void> scheduleReminder({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String frequency = 'daily', // daily, weekly, monthly
  }) async {
    try {
      switch (frequency) {
        case 'daily':
          await _notifications.zonedSchedule(
            id,
            title,
            body,
            tz.TZDateTime.from(scheduledTime, tz.local),
            const NotificationDetails(
              android: AndroidNotificationDetails(
                'skincare_reminders',
                'Skincare Reminders',
                channelDescription: 'Reminders for your skincare routine',
                importance: Importance.high,
                priority: Priority.high,
                showWhen: true,
              ),
            ),
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
            matchDateTimeComponents: DateTimeComponents.time,
          );
          break;
          
        case 'weekly':
          await _notifications.zonedSchedule(
            id,
            title,
            body,
            tz.TZDateTime.from(scheduledTime, tz.local),
            const NotificationDetails(
              android: AndroidNotificationDetails(
                'skincare_reminders',
                'Skincare Reminders',
                channelDescription: 'Reminders for your skincare routine',
                importance: Importance.high,
                priority: Priority.high,
                showWhen: true,
              ),
            ),
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
            matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          );
          break;
          
        case 'monthly':
          await _notifications.zonedSchedule(
            id,
            title,
            body,
            tz.TZDateTime.from(scheduledTime, tz.local),
            const NotificationDetails(
              android: AndroidNotificationDetails(
                'skincare_reminders',
                'Skincare Reminders',
                channelDescription: 'Reminders for your skincare routine',
                importance: Importance.high,
                priority: Priority.high,
                showWhen: true,
              ),
            ),
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
            matchDateTimeComponents: DateTimeComponents.dayOfMonthAndTime,
          );
          break;
          
        default:
          // One-time reminder
          await _notifications.zonedSchedule(
            id,
            title,
            body,
            tz.TZDateTime.from(scheduledTime, tz.local),
            const NotificationDetails(
              android: AndroidNotificationDetails(
                'skincare_reminders',
                'Skincare Reminders',
                channelDescription: 'Reminders for your skincare routine',
                importance: Importance.high,
                priority: Priority.high,
                showWhen: true,
              ),
            ),
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
          );
      }
      
      print('Reminder scheduled for: $scheduledTime with frequency: $frequency');
    } catch (e) {
      print('Error scheduling reminder: $e');
    }
  }
  
  static Future<void> scheduleMultipleDailyReminders({
    required int baseId,
    required String title,
    required String body,
    required DateTime startTime,
    required int countPerDay,
    required int intervalHours,
  }) async {
    // Cancel any existing reminders with this base ID
    for (int i = 0; i < countPerDay; i++) {
      await cancelReminder(baseId + i);
    }
    
    // Schedule multiple reminders throughout the day
    for (int i = 0; i < countPerDay; i++) {
      final reminderTime = startTime.add(Duration(hours: i * intervalHours));
      await scheduleReminder(
        id: baseId + i,
        title: title,
        body: body,
        scheduledTime: reminderTime,
      );
    }
  }
  
  static Future<void> cancelReminder(int id) async {
    await _notifications.cancel(id);
  }
  
  static Future<void> cancelAllReminders() async {
    await _notifications.cancelAll();
  }
  
  static Future<void> saveReminder(String key, Map<String, dynamic> reminder) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> reminders = prefs.getStringList('reminders') ?? [];
    
    // Remove existing reminder with same key
    reminders.removeWhere((r) => r.contains('"key":"$key"'));
    
    // Add new reminder as JSON string
    reminders.add(jsonEncode(reminder));
    await prefs.setStringList('reminders', reminders);
  }
  
  static Future<List<Map<String, dynamic>>> getReminders() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> reminders = prefs.getStringList('reminders') ?? [];
    
    // Parse JSON strings back to Map objects
    return reminders.map((r) {
      try {
        return Map<String, dynamic>.from(jsonDecode(r));
      } catch (e) {
        print('Error parsing reminder: $e');
        return {
          'key': 'default',
          'title': 'Skincare Reminder',
          'body': 'Time for your skincare routine!',
          'time': '09:00',
        };
      }
    }).toList();
  }
}