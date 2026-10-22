import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../utils/date_utils.dart';
import '../utils/medication_reminder.dart';
import '../utils/night_quiet_window.dart';

/// Last notification payload that launched or was tapped. UI consumes it.
final ValueNotifier<String?> notificationLaunchPayload = ValueNotifier(null);

class NotificationService {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const feedingNotificationId = 1001;
  static const weighNotificationId = 1002;
  static const weeklyReportNotificationId = 1003;
  static const weeklyReportPayload = 'weekly-report';
  static const _medicationIdBase = 200000;
  static const _dailyMedicationIdBase = 500000;
  static const _vaccineIdBase = 300000;
  static const _appointmentIdBase = 400000;
  static const _birthdayIdBase = 600000;
  static const _monthiversaryIdBase = 610000;

  /// Recurring daily match so the OS keeps the alarm after the app is killed.
  static const DateTimeComponents dailyMatchComponents =
      DateTimeComponents.time;

  static const _androidChannel = AndroidNotificationDetails(
    'cerebro_reminders',
    'Reminders',
    channelDescription:
        'Feeding, weigh, medication, vaccine, and appointment reminders',
    importance: Importance.high,
    priority: Priority.high,
  );

  bool get isInitialized => _initialized;

  Future<void> init() async {
    if (_initialized) return;
    tzdata.initializeTimeZones();
    try {
      final name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const linux = LinuxInitializationSettings(defaultActionName: 'Open');
    try {
      await _plugin.initialize(
        const InitializationSettings(
          android: android,
          iOS: darwin,
          macOS: darwin,
          linux: linux,
        ),
        onDidReceiveNotificationResponse: _onNotificationResponse,
      );
      await _captureLaunchPayload();
    } catch (_) {
      // Tests and hosts without the plugin still start.
    }
    _initialized = true;
  }

  Future<void> _captureLaunchPayload() async {
    try {
      final details = await _plugin.getNotificationAppLaunchDetails();
      if (details?.didNotificationLaunchApp == true) {
        _storePayload(details?.notificationResponse?.payload);
      }
    } catch (_) {
      // Plugin missing in tests / unsupported hosts.
    }
  }

  static void _onNotificationResponse(NotificationResponse response) {
    _storePayload(response.payload);
  }

  static void _storePayload(String? payload) {
    if (payload == null || payload.isEmpty) return;
    notificationLaunchPayload.value = payload;
  }

  Future<bool> requestPermission() async {
    await init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      return await ios.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
    final mac = _plugin
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >();
    if (mac != null) {
      return await mac.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
    return true;
  }

  Future<void> scheduleFeedingReminder(
    DateTime at, {
    int? quietStartMinutes,
    int? quietEndMinutes,
    bool sleepInProgress = false,
    bool suppressNightFeeding = true,
    String title = 'Cerebro',
    String body = 'Time to feed',
  }) async {
    var when = at;
    if (suppressNightFeeding) {
      if (sleepInProgress) return;
      when = NightQuietWindow.postponeToWindowEnd(
        at,
        startMinutes:
            quietStartMinutes ?? NightQuietWindow.fallbackStartMinutes,
        endMinutes: quietEndMinutes ?? NightQuietWindow.fallbackEndMinutes,
      );
    }
    await _schedule(feedingNotificationId, title, body, when);
  }

  Future<void> scheduleWeighReminder(
    DateTime at, {
    String title = 'Cerebro',
    String body = 'Time to weigh the baby',
  }) async {
    await _schedule(weighNotificationId, title, body, at);
  }

  /// Repeats every Monday at 09:00 local. Reuses the existing reminder channel.
  Future<void> scheduleWeeklyReportReminder({
    String title = 'Cerebro',
    String body = 'Weekly report',
    DateTime? now,
  }) async {
    try {
      await init();
      final at = nextWeekdayTime(
        now ?? DateTime.now(),
        weekday: DateTime.monday,
        hour: 9,
        minute: 0,
      );
      const details = NotificationDetails(
        android: _androidChannel,
        iOS: DarwinNotificationDetails(),
      );
      await _plugin.zonedSchedule(
        weeklyReportNotificationId,
        title,
        body,
        _toTz(at),
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        payload: weeklyReportPayload,
      );
    } on UnimplementedError {
      return;
    } catch (_) {
      return;
    }
  }

  Future<void> scheduleMedication(
    String id,
    String title,
    DateTime at, {
    String body = 'Medication due',
  }) async {
    await _schedule(idForMedication(id), title, body, at);
  }

  /// Repeats every day at [minutesFromMidnight]. Does not use quiet hours —
  /// night doses still need a reminder.
  Future<void> scheduleDailyMedication({
    required String id,
    required String title,
    required String body,
    required int minutesFromMidnight,
  }) async {
    try {
      await init();
      final notificationId = idForDailyMedication(id);
      final at = nextDailyOccurrence(minutesFromMidnight);
      const details = NotificationDetails(
        android: _androidChannel,
        iOS: DarwinNotificationDetails(),
      );
      await _plugin.zonedSchedule(
        notificationId,
        title,
        body,
        _toTz(at),
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: dailyMatchComponents,
        payload: medicationReminderPayload(id),
      );
    } on UnimplementedError {
      return;
    } catch (_) {
      return;
    }
  }

  Future<void> cancelDailyMedication(String id) async {
    try {
      await cancel(idForDailyMedication(id));
    } catch (_) {
      return;
    }
  }

  Future<void> scheduleVaccine(
    String id,
    String title,
    DateTime at, {
    String body = 'Vaccine due',
  }) async {
    await _schedule(idForVaccine(id), title, body, at);
  }

  Future<void> scheduleAppointment(
    String id,
    String title,
    DateTime at, {
    String body = 'Appointment',
  }) async {
    await _schedule(idForAppointment(id), title, body, at);
  }

  Future<void> scheduleBirthday({
    required String babyId,
    required String title,
    required String body,
    required DateTime at,
  }) async {
    await _schedule(idForBirthday(babyId), title, body, at);
  }

  Future<void> scheduleMonthiversary({
    required String babyId,
    required int index,
    required String title,
    required String body,
    required DateTime at,
  }) async {
    await _schedule(idForMonthiversary(babyId, index), title, body, at);
  }

  Future<void> cancelVaccine(String id) => cancel(idForVaccine(id));

  Future<void> cancelAppointment(String id) => cancel(idForAppointment(id));

  Future<void> cancelAll() async {
    if (!_initialized) return;
    await _plugin.cancelAll();
  }

  Future<void> cancel(int id) async {
    if (!_initialized) return;
    await _plugin.cancel(id);
  }

  static int idForMedication(String id) {
    return _medicationIdBase + (id.hashCode & 0x3fffffff) % 100000;
  }

  static int idForDailyMedication(String id) {
    return _dailyMedicationIdBase + (id.hashCode & 0x3fffffff) % 100000;
  }

  static int idForVaccine(String id) {
    return _vaccineIdBase + (id.hashCode & 0x3fffffff) % 100000;
  }

  static int idForAppointment(String id) {
    return _appointmentIdBase + (id.hashCode & 0x3fffffff) % 100000;
  }

  static int idForBirthday(String babyId) {
    return _birthdayIdBase + (babyId.hashCode & 0x3fffffff) % 10000;
  }

  static int idForMonthiversary(String babyId, int index) {
    return _monthiversaryIdBase +
        ((babyId.hashCode & 0x3fffffff) % 1000) * 16 +
        (index % 16);
  }

  /// Quiet hours wrap midnight: [start, 24) U [0, end). Hour API for tests.
  static bool isQuietHour(DateTime at, {int start = 22, int end = 7}) {
    return NightQuietWindow.isInWindow(
      at,
      startMinutes: start * 60,
      endMinutes: end * 60,
    );
  }

  Future<void> _schedule(int id, String title, String body, DateTime at) async {
    await init();
    if (!at.isAfter(DateTime.now())) return;
    const details = NotificationDetails(
      android: _androidChannel,
      iOS: DarwinNotificationDetails(),
    );
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        _toTz(at),
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } on UnimplementedError {
      return;
    }
  }

  tz.TZDateTime _toTz(DateTime at) {
    final local = at.isUtc ? at.toLocal() : at;
    return tz.TZDateTime(
      tz.local,
      local.year,
      local.month,
      local.day,
      local.hour,
      local.minute,
      local.second,
    );
  }
}
