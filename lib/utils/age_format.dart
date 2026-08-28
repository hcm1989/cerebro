import '../l10n/app_localizations.dart';
import 'baby_age.dart';

String formatChronologicalAge(AppLocalizations l10n, BabyAge age) {
  return formatAgeSpan(
    l10n,
    days: age.calendarDays,
    weeks: age.calendarWeeks,
    weekDays: age.weekRemainderDays,
    months: age.calendarMonths,
    monthDays: age.monthRemainderDays,
  );
}

String? formatCorrectedAge(AppLocalizations l10n, BabyAge age) {
  if (!age.isPreterm || age.correctedDays == null) return null;
  return formatAgeSpan(
    l10n,
    days: age.correctedDays!,
    weeks: age.correctedWeeks ?? 0,
    weekDays: age.correctedWeekRemainderDays ?? 0,
    months: age.correctedMonths ?? 0,
    monthDays: age.correctedMonthRemainderDays ?? 0,
  );
}

String formatAgeSpan(
  AppLocalizations l10n, {
  required int days,
  required int weeks,
  required int weekDays,
  required int months,
  required int monthDays,
}) {
  if (days < 0) {
    return l10n.ageBeforeTerm(
      formatAgeSpan(
        l10n,
        days: -days,
        weeks: -weeks,
        weekDays: -weekDays,
        months: -months,
        monthDays: -monthDays,
      ),
    );
  }
  if (months >= 2) {
    if (monthDays == 0) return l10n.monthsCount(months);
    return l10n.ageJoined(l10n.monthsCount(months), l10n.daysCount(monthDays));
  }
  if (days >= 14) {
    if (weekDays == 0) return l10n.weeksCount(weeks);
    return l10n.ageJoined(l10n.weeksCount(weeks), l10n.daysCount(weekDays));
  }
  return l10n.daysCount(days);
}
