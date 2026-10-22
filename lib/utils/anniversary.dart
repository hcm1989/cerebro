import '../models/baby_profile.dart';
import 'date_utils.dart';

enum AnniversaryKind { birthday, monthiversary }

class AnniversaryEvent {
  const AnniversaryEvent({
    required this.kind,
    required this.date,
    required this.ageCount,
    required this.babyId,
    required this.babyName,
  });

  final AnniversaryKind kind;
  final DateTime date;
  final int ageCount;
  final String babyId;
  final String babyName;
}

/// Last day of [month] in [year] (month is 1–12).
int lastDayOfMonth(int year, int month) {
  return DateTime(year, month + 1, 0).day;
}

/// Birth day-of-month clamped to the last day of [year]/[month].
DateTime occurrenceInMonth(DateTime birth, int year, int month) {
  final birthDay = startOfLocalDay(birth).day;
  final last = lastDayOfMonth(year, month);
  return DateTime(year, month, birthDay > last ? last : birthDay);
}

DateTime birthdayInYear(DateTime birth, int year) {
  final local = startOfLocalDay(birth);
  return occurrenceInMonth(local, year, local.month);
}

bool isBirthdayOn(DateTime birth, DateTime date) {
  final day = startOfLocalDay(date);
  return isSameLocalDay(day, birthdayInYear(birth, day.year));
}

int birthdayYears(DateTime birth, DateTime date) {
  return startOfLocalDay(date).year - startOfLocalDay(birth).year;
}

int monthiversaryMonths(DateTime birth, DateTime date) {
  final b = startOfLocalDay(birth);
  final d = startOfLocalDay(date);
  return (d.year - b.year) * 12 + (d.month - b.month);
}

bool isMonthiversaryOn(DateTime birth, DateTime date) {
  final day = startOfLocalDay(date);
  final occ = occurrenceInMonth(birth, day.year, day.month);
  if (!isSameLocalDay(day, occ)) return false;
  if (isBirthdayOn(birth, day)) return false;
  return monthiversaryMonths(birth, day) >= 1;
}

/// First birthday on or after [from] with age ≥ 1 year.
DateTime nextBirthdayDate(DateTime birth, DateTime from) {
  final start = startOfLocalDay(from);
  var candidate = birthdayInYear(birth, start.year);
  if (candidate.isBefore(start)) {
    candidate = birthdayInYear(birth, start.year + 1);
  }
  if (birthdayYears(birth, candidate) < 1) {
    candidate = birthdayInYear(birth, startOfLocalDay(birth).year + 1);
    if (candidate.isBefore(start)) {
      candidate = birthdayInYear(birth, start.year + 1);
    }
  }
  return candidate;
}

/// First mêsversário on or after [from], skipping the birthday.
DateTime nextMonthiversaryDate(DateTime birth, DateTime from) {
  final start = startOfLocalDay(from);
  var year = start.year;
  var month = start.month;
  for (var i = 0; i < 36; i++) {
    final candidate = occurrenceInMonth(birth, year, month);
    if (!candidate.isBefore(start) &&
        !isBirthdayOn(birth, candidate) &&
        monthiversaryMonths(birth, candidate) >= 1) {
      return candidate;
    }
    month += 1;
    if (month > 12) {
      month = 1;
      year += 1;
    }
  }
  return occurrenceInMonth(birth, year, month);
}

AnniversaryEvent? todayAnniversary({
  required BabyProfile baby,
  required DateTime now,
  required bool birthdayEnabled,
  required bool monthiversaryEnabled,
}) {
  final today = startOfLocalDay(now);
  final name = baby.name.trim();
  if (birthdayEnabled && isBirthdayOn(baby.birthDate, today)) {
    final years = birthdayYears(baby.birthDate, today);
    if (years >= 1) {
      return AnniversaryEvent(
        kind: AnniversaryKind.birthday,
        date: today,
        ageCount: years,
        babyId: baby.id,
        babyName: name,
      );
    }
  }
  if (monthiversaryEnabled && isMonthiversaryOn(baby.birthDate, today)) {
    return AnniversaryEvent(
      kind: AnniversaryKind.monthiversary,
      date: today,
      ageCount: monthiversaryMonths(baby.birthDate, today),
      babyId: baby.id,
      babyName: name,
    );
  }
  return null;
}

DateTime atHour(DateTime date, int hour) {
  final day = startOfLocalDay(date);
  return DateTime(day.year, day.month, day.day, hour);
}

/// First date on or after [now] whose 09:00 is still in the future.
DateTime _searchFrom(DateTime now, {int hour = 9}) {
  final today = startOfLocalDay(now);
  final todayAt = atHour(today, hour);
  if (todayAt.isAfter(now)) return today;
  return addLocalDays(today, 1);
}

DateTime nextBirthdayNotificationAt(DateTime birth, DateTime now) {
  final date = nextBirthdayDate(birth, _searchFrom(now));
  return atHour(date, 9);
}

List<DateTime> upcomingMonthiversaryNotificationAts(
  DateTime birth,
  DateTime now, {
  int count = 6,
}) {
  final ats = <DateTime>[];
  var cursor = _searchFrom(now);
  for (var i = 0; i < count; i++) {
    final date = nextMonthiversaryDate(birth, cursor);
    ats.add(atHour(date, 9));
    cursor = addLocalDays(date, 1);
  }
  return ats;
}

String formatDayMonth(DateTime date) {
  final local = startOfLocalDay(date);
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  return '$day/$month';
}
