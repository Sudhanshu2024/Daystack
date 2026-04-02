import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

import '../../data/models/models.dart';
import 'shift_calculator.dart';

class NotificationScheduler {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();
    final String timeZoneName = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZoneName));

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _notificationsPlugin.initialize(initializationSettings);
  }

  static Future<void> scheduleHabitReminder({
    required Habit habit,
    required ShiftModel shift,
    required DateTime date, 
  }) async {
    // If habit is paused or date before start date, ignore
    if (habit.isPaused || date.isBefore(DateTime(habit.startDate.year, habit.startDate.month, habit.startDate.day))) {
      return;
    }

    final ShiftType type = _parseShiftType(shift.shiftType);
    final SlotConfig config = ShiftCalculator.getSlotConfig(type);
    
    // Find slot
    final slot = config.slots.firstWhere(
      (s) => s.id == habit.timeSlotId,
      orElse: () => config.slots.first,
    );

    // Calculate actual scheduled time based on shift start
    final shiftStart = DateTime(date.year, date.month, date.day, shift.startHour, shift.startMinute);
    final scheduledTime = shiftStart.add(slot.relativeOffset);

    // Don't schedule in the past
    if (scheduledTime.isBefore(DateTime.now())) {
      return;
    }

    final tz.TZDateTime tzScheduledTime = tz.TZDateTime.from(scheduledTime, tz.local);

    final androidDetails = AndroidNotificationDetails(
      'habit_reminders',
      'Habit Reminders',
      channelDescription: 'Reminders to complete your habits',
      importance: Importance.high,
      priority: Priority.high,
      sound: habit.soundAsset == 'default' ? null : RawResourceAndroidNotificationSound(habit.soundAsset),
    );

    final iosDetails = DarwinNotificationDetails(
      sound: habit.soundAsset == 'default' ? null : '${habit.soundAsset}.aiff',
    );

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Generate a unique ID based on habit and date
    final int notificationId = '${habit.id}_${date.year}${date.month}${date.day}'.hashCode;

    await _notificationsPlugin.zonedSchedule(
      notificationId,
      'Time for ${habit.name}',
      'It is your ${slot.name} time!',
      tzScheduledTime,
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static ShiftType _parseShiftType(String typeStr) {
    switch (typeStr) {
      case 'morning': return ShiftType.morning;
      case 'evening': return ShiftType.evening;
      case 'night': return ShiftType.night;
      default: return ShiftType.custom;
    }
  }

  static Future<void> cancelAll() async {
    await _notificationsPlugin.cancelAll();
  }
}
