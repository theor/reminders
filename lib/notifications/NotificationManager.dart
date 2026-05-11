import 'dart:io';
import 'dart:ui';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:medicinereminder/database/moor_database.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

const _channelId = 'reminders';
const _channelName = 'Reminders';
const _actionDone = 'action_done';
const _actionSnooze10 = 'action_snooze_10';
const _actionSnooze30 = 'action_snooze_30';

// Name used by IsolateNameServer so the background isolate can signal the main
// isolate to refresh after a Done action.
const _donePortName = 'medicine_reminder.done';

final _plugin = FlutterLocalNotificationsPlugin();

// ActionBroadcastReceiver always starts a background Flutter engine for action
// buttons — onDidReceiveNotificationResponse is never called for actions, only
// this function is. It runs in a separate Dart isolate.
@pragma('vm:entry-point')
void _backgroundNotificationHandler(NotificationResponse response) async {
  if (response.actionId == _actionDone) {
    final id = response.id ?? 0;
    await AppDatabase().decrementStock(id);
    // Signal the main isolate to invalidate its cache and refresh the UI.
    IsolateNameServer.lookupPortByName(_donePortName)?.send(id);
  } else if (response.actionId == _actionSnooze10 ||
      response.actionId == _actionSnooze30) {
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/launcher_icon'),
      ),
    );
    final minutes = response.actionId == _actionSnooze10 ? 10 : 30;
    await _scheduleSnoozed(response.id ?? 0, response.payload ?? '', minutes);
  }
}

Future<void> _scheduleSnoozed(int id, String payload, int minutes) async {
  final snoozedTime =
      tz.TZDateTime.now(tz.UTC).add(Duration(minutes: minutes));
  await _plugin.zonedSchedule(
    id + 10000,
    'Reminder',
    payload,
    snoozedTime,
    _buildDetails(),
    androidScheduleMode: AndroidScheduleMode.alarmClock,
    uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
    payload: payload,
  );
}

NotificationDetails _buildDetails({String? lowStockBigText}) {
  if (Platform.isAndroid) {
    const actions = [
      AndroidNotificationAction(_actionDone, 'Done', cancelNotification: true),
      AndroidNotificationAction(_actionSnooze10, 'Snooze 10 min',
          cancelNotification: true),
      AndroidNotificationAction(_actionSnooze30, 'Snooze 30 min',
          cancelNotification: true),
    ];
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: 'Reminder notifications',
        importance: Importance.max,
        priority: Priority.max,
        playSound: true,
        enableVibration: true,
        visibility: NotificationVisibility.public,
        icon: '@mipmap/launcher_icon',
        color: lowStockBigText != null ? const Color(0xFFFF6600) : null,
        styleInformation: lowStockBigText != null
            ? BigTextStyleInformation(lowStockBigText)
            : null,
        actions: actions,
      ),
    );
  }
  return const NotificationDetails();
}

class NotificationManager {
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized || !Platform.isAndroid) return;
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('America/Toronto'));

    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/launcher_icon'),
      ),
      onDidReceiveBackgroundNotificationResponse: _backgroundNotificationHandler,
    );

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(const AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: 'Reminder notifications',
      importance: Importance.max,
    ));
    await android?.requestNotificationsPermission();
    await android?.requestExactAlarmsPermission();

    _initialized = true;
  }

  void showNotificationDaily(
      int id, String title, String body, int hour, int minute, {int? stock}) {
    if (!Platform.isAndroid) return;
    final now = DateTime.now();
    var time = DateTime(now.year, now.month, now.day, hour, minute);
    if (time.isBefore(now)) {
      time = time.add(const Duration(days: 1));
    }
    final payload = '$title: $body';
    final lowStock = stock != null && stock < 10;
    final notifTitle = lowStock ? '⚠️ Low Stock Reminder' : 'Reminder';
    final bigText = lowStock
        ? '$title: $body\n⚠️ Only $stock left — time to restock!'
        : null;
    _plugin.zonedSchedule(
      id,
      notifTitle,
      payload,
      tz.TZDateTime.from(time, tz.local),
      _buildDetails(lowStockBigText: bigText),
      androidScheduleMode: AndroidScheduleMode.alarmClock,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: payload,
    );
  }

  void testReminder(int id, String title, String body, {int? stock}) {
    if (!Platform.isAndroid) return;
    final payload = '$title: $body';
    final lowStock = stock != null && stock < 10;
    final notifTitle = lowStock ? '⚠️ Low Stock Reminder' : 'Reminder';
    final bigText = lowStock
        ? '$title: $body\n⚠️ Only $stock left — time to restock!'
        : null;
    _plugin.zonedSchedule(
      id,
      notifTitle,
      payload,
      tz.TZDateTime.now(tz.local).add(const Duration(seconds: 5)),
      _buildDetails(lowStockBigText: bigText),
      androidScheduleMode: AndroidScheduleMode.alarmClock,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );
  }

  void removeReminder(int id) {
    if (!Platform.isAndroid) return;
    _plugin.cancel(id);
  }
}
