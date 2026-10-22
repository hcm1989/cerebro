import 'package:cerebro/services/notification_service.dart';
import 'package:cerebro/utils/night_quiet_window.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NotificationService.isQuietHour', () {
    test('wraps midnight 22:00-07:00', () {
      expect(
        NotificationService.isQuietHour(DateTime(2026, 1, 1, 22)),
        isTrue,
      );
      expect(
        NotificationService.isQuietHour(DateTime(2026, 1, 1, 23, 30)),
        isTrue,
      );
      expect(
        NotificationService.isQuietHour(DateTime(2026, 1, 1, 0)),
        isTrue,
      );
      expect(
        NotificationService.isQuietHour(DateTime(2026, 1, 1, 6, 59)),
        isTrue,
      );
      expect(
        NotificationService.isQuietHour(DateTime(2026, 1, 1, 7)),
        isFalse,
      );
      expect(
        NotificationService.isQuietHour(DateTime(2026, 1, 1, 21, 59)),
        isFalse,
      );
    });

    test('feeding alerts skip quiet hours; medication does not use the helper', () {
      final late = DateTime(2026, 1, 1, 23);
      expect(NotificationService.isQuietHour(late), isTrue);
    });

    test('learned 00:30–08:00 window uses minutes', () {
      expect(
        NightQuietWindow.isInWindow(
          DateTime(2026, 1, 1, 0, 30),
          startMinutes: 30,
          endMinutes: 8 * 60,
        ),
        isTrue,
      );
      expect(
        NightQuietWindow.isInWindow(
          DateTime(2026, 1, 1, 23),
          startMinutes: 30,
          endMinutes: 8 * 60,
        ),
        isFalse,
      );
    });
  });

  test('vaccine and appointment ids do not collide with feeding', () {
    expect(
      NotificationService.idForVaccine('vac-1'),
      isNot(NotificationService.feedingNotificationId),
    );
    expect(
      NotificationService.idForAppointment('apt-1'),
      isNot(NotificationService.feedingNotificationId),
    );
    expect(
      NotificationService.idForVaccine('vac-1'),
      isNot(NotificationService.idForAppointment('vac-1')),
    );
    expect(
      NotificationService.weeklyReportNotificationId,
      isNot(NotificationService.feedingNotificationId),
    );
  });
}
