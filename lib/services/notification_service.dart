import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const feedingNotificationId = 1001;
  static const weighNotificationId = 1002;
  static const _medicationIdBase = 200000;
  static const _vaccineIdBase = 300000;
  static const _appointmentIdBase = 400000;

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
    await _plugin.initialize(
      const InitializationSettings(
        android: android,
        iOS: darwin,
        macOS: darwin,
        linux: linux,
      ),
    );
    _initialized = true;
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
    int quietHoursStart = 22,
    int quietHoursEnd = 7,
    String title = 'Cerebro',
    String body = 'Time to feed',
  }) async {
    if (isQuietHour(at, start: quietHoursStart, end: quietHoursEnd)) return;
    await _schedule(feedingNotificationId, title, body, at);
  }

  Future<void> scheduleWeighReminder(
    DateTime at, {
    int quietHoursStart = 22,
    int quietHoursEnd = 7,
    String title = 'Cerebro',
    String body = 'Time to weigh the baby',
  }) async {
    if (isQuietHour(at, start: quietHoursStart, end: quietHoursEnd)) return;
    await _schedule(weighNotificationId, title, body, at);
  }

  Future<void> scheduleMedication(
    String id,
    String title,
    DateTime at, {
    String body = 'Medication due',
  }) async {
    await _schedule(idForMedication(id), title, body, at);
  }

  Future<void> scheduleVaccine(
    String id,
    String title,
    DateTime at, {
    int quietHoursStart = 22,
    int quietHoursEnd = 7,
    String body = 'Vaccine due',
  }) async {
    if (isQuietHour(at, start: quietHoursStart, end: quietHoursEnd)) return;
    await _schedule(idForVaccine(id), title, body, at);
  }

  Future<void> scheduleAppointment(
    String id,
    String title,
    DateTime at, {
    int quietHoursStart = 22,
    int quietHoursEnd = 7,
    String body = 'Appointment',
  }) async {
    if (isQuietHour(at, start: quietHoursStart, end: quietHoursEnd)) return;
    await _schedule(idForAppointment(id), title, body, at);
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

  static int idForVaccine(String id) {
    return _vaccineIdBase + (id.hashCode & 0x3fffffff) % 100000;
  }

  static int idForAppointment(String id) {
    return _appointmentIdBase + (id.hashCode & 0x3fffffff) % 100000;
  }

  /// Quiet hours wrap midnight: [start, 24) U [0, end).
  static bool isQuietHour(
    DateTime at, {
    int start = 22,
    int end = 7,
  }) {
    final hour = at.hour;
    if (start == end) return false;
    if (start > end) return hour >= start || hour < end;
    return hour >= start && hour < end;
  }

  Future<void> _schedule(
    int id,
    String title,
    String body,
    DateTime at,
  ) async {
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
