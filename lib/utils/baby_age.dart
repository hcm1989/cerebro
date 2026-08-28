import '../models/baby_profile.dart';
import 'date_utils.dart';

/// Chronological and (when preterm data exists) corrected age.
class BabyAge {
  const BabyAge({
    required this.calendarDays,
    required this.calendarWeeks,
    required this.weekRemainderDays,
    required this.calendarMonths,
    required this.monthRemainderDays,
    required this.daysBornEarly,
    required this.isPreterm,
    this.correctedDays,
    this.correctedWeeks,
    this.correctedWeekRemainderDays,
    this.correctedMonths,
    this.correctedMonthRemainderDays,
  });

  final int calendarDays;
  final int calendarWeeks;
  final int weekRemainderDays;
  final int calendarMonths;
  final int monthRemainderDays;

  /// Positive when born before the due date / before 40 weeks.
  final int daysBornEarly;
  final bool isPreterm;

  final int? correctedDays;
  final int? correctedWeeks;
  final int? correctedWeekRemainderDays;
  final int? correctedMonths;
  final int? correctedMonthRemainderDays;

  /// Days used for age-band lookup (corrected when preterm, else chronological).
  int get bandDays {
    if (isPreterm && correctedDays != null) {
      return correctedDays! < 0 ? 0 : correctedDays!;
    }
    return calendarDays < 0 ? 0 : calendarDays;
  }

  static const termWeeks = 40;
  static const pretermBeforeWeeks = 37;

  static BabyAge compute(BabyProfile profile, {DateTime? now}) {
    final clock = startOfLocalDay((now ?? DateTime.now()).toLocal());
    final birth = startOfLocalDay(profile.birthDate.toLocal());
    final chrono = _span(birth, clock);
    final daysEarly = _daysBornEarly(profile, birth);
    final preterm = _isPreterm(profile, daysEarly);

    AgeSpan? corrected;
    if (daysEarly > 0) {
      final termAnchor = birth.add(Duration(days: daysEarly));
      corrected = _span(termAnchor, clock);
    }

    return BabyAge(
      calendarDays: chrono.days,
      calendarWeeks: chrono.weeks,
      weekRemainderDays: chrono.weekDays,
      calendarMonths: chrono.months,
      monthRemainderDays: chrono.monthDays,
      daysBornEarly: daysEarly,
      isPreterm: preterm,
      correctedDays: corrected?.days,
      correctedWeeks: corrected?.weeks,
      correctedWeekRemainderDays: corrected?.weekDays,
      correctedMonths: corrected?.months,
      correctedMonthRemainderDays: corrected?.monthDays,
    );
  }

  static bool _isPreterm(BabyProfile profile, int daysEarly) {
    final weeks = profile.gestationalWeeks;
    if (weeks != null && weeks < pretermBeforeWeeks) return true;
    return daysEarly >= 14;
  }

  static int _daysBornEarly(BabyProfile profile, DateTime birth) {
    final due = profile.dueDate;
    if (due != null) {
      final dueDay = startOfLocalDay(due.toLocal());
      final early = dueDay.difference(birth).inDays;
      return early > 0 ? early : 0;
    }
    final weeks = profile.gestationalWeeks;
    if (weeks != null && weeks < termWeeks) {
      return (termWeeks - weeks) * 7;
    }
    return 0;
  }
}

class AgeSpan {
  const AgeSpan({
    required this.days,
    required this.weeks,
    required this.weekDays,
    required this.months,
    required this.monthDays,
  });

  final int days;
  final int weeks;
  final int weekDays;
  final int months;
  final int monthDays;
}

AgeSpan _span(DateTime start, DateTime end) {
  if (end.isBefore(start)) {
    final forward = _span(end, start);
    return AgeSpan(
      days: -forward.days,
      weeks: -forward.weeks,
      weekDays: -forward.weekDays,
      months: -forward.months,
      monthDays: -forward.monthDays,
    );
  }
  // UTC date-only so DST does not drop a calendar day.
  final days = DateTime.utc(end.year, end.month, end.day)
      .difference(DateTime.utc(start.year, start.month, start.day))
      .inDays;
  var months = (end.year - start.year) * 12 + end.month - start.month;
  var monthDays = end.day - start.day;
  if (monthDays < 0) {
    months -= 1;
    final previousMonthLastDay = DateTime(end.year, end.month, 0).day;
    monthDays = previousMonthLastDay + end.day - start.day;
  }
  return AgeSpan(
    days: days,
    weeks: days ~/ 7,
    weekDays: days % 7,
    months: months,
    monthDays: monthDays,
  );
}
