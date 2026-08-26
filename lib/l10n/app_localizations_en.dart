// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Cerebro';

  @override
  String themeTooltip(String mode) {
    return 'Theme: $mode';
  }

  @override
  String get themeModeSystem => 'system';

  @override
  String get themeModeLight => 'light';

  @override
  String get themeModeDark => 'dark';

  @override
  String get nightModeTooltip => 'Night mode';

  @override
  String get languageTooltip => 'Language';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePortuguesePortugal => 'Português (Portugal)';

  @override
  String get feeding => 'Feeding';

  @override
  String get sleep => 'Sleep';

  @override
  String get diaper => 'Diaper';

  @override
  String get weight => 'Weight';

  @override
  String get water => 'Water';

  @override
  String get todaysHistory => 'Today\'s history';

  @override
  String get statistics => 'Statistics';

  @override
  String get today => 'Today';

  @override
  String get nothingLoggedYet => 'Nothing logged yet today';

  @override
  String get feedings => 'Feedings';

  @override
  String get diapers => 'Diapers';

  @override
  String get baby => 'Baby';

  @override
  String milliliters(int ml) {
    return '$ml ml';
  }

  @override
  String kilograms(String kg) {
    return '$kg kg';
  }

  @override
  String get kind => 'Kind';

  @override
  String get breast => 'Breast';

  @override
  String get bottle => 'Bottle';

  @override
  String get side => 'Side';

  @override
  String get left => 'Left';

  @override
  String get right => 'Right';

  @override
  String get both => 'Both';

  @override
  String get duration => 'Duration';

  @override
  String minutesValue(int minutes) {
    return '$minutes min';
  }

  @override
  String get minusFiveMin => '−5 min';

  @override
  String get plusFiveMin => '+5 min';

  @override
  String get amountMl => 'Amount (ml)';

  @override
  String get amountMlOptional => 'Amount (ml, optional)';

  @override
  String get hintMl => 'ml';

  @override
  String get notes => 'Notes';

  @override
  String get optional => 'Optional';

  @override
  String get save => 'Save';

  @override
  String get errorAmountMl => 'Enter an amount greater than 0 ml';

  @override
  String inProgressSince(String time) {
    return 'In progress since $time';
  }

  @override
  String get endNow => 'End now';

  @override
  String get startNow => 'Start now';

  @override
  String get logCompletedSleep => 'Log a completed sleep';

  @override
  String get start => 'Start';

  @override
  String get end => 'End';

  @override
  String get now => 'Now';

  @override
  String get minusFifteenMin => '−15 min';

  @override
  String get minusThirtyMin => '−30 min';

  @override
  String get minusOneHour => '−1 h';

  @override
  String get qualityOptional => 'Quality (optional)';

  @override
  String get errorEndAfterStart => 'End must be after start';

  @override
  String get tapToSaveNow => 'Tap to save now';

  @override
  String get wet => 'Wet';

  @override
  String get dirty => 'Dirty';

  @override
  String get wetAndDirty => 'Wet and dirty';

  @override
  String get subject => 'Subject';

  @override
  String get mother => 'Mother';

  @override
  String get weightKg => 'Weight (kg)';

  @override
  String get hintKg => 'kg';

  @override
  String get date => 'Date';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get errorWeightKg => 'Enter a weight in kg';

  @override
  String get quickAdd => 'Quick add';

  @override
  String get customAmountMl => 'Custom amount (ml)';

  @override
  String get history => 'History';

  @override
  String get noEntriesToday => 'No entries yet today.';

  @override
  String inProgressDuration(String duration) {
    return 'In progress · $duration';
  }

  @override
  String weightSubjectValue(String subject, String kg) {
    return '$subject $kg kg';
  }

  @override
  String get stats => 'Stats';

  @override
  String get dailyTotals => 'Daily totals';

  @override
  String get averagesSevenDays => 'Averages (7 days)';

  @override
  String get averageSleepDuration => 'Average sleep duration';

  @override
  String get averageFeedingInterval => 'Average interval between feedings';

  @override
  String get needTwoBabyWeights => 'Need at least two baby weight entries.';

  @override
  String get overallGain => 'Overall gain';

  @override
  String get weeklyGain => 'Weekly gain';

  @override
  String get lastIntervalGain => 'Last interval gain';

  @override
  String gramsPerDay(String grams) {
    return '$grams g/day';
  }

  @override
  String get noBabyWeightChart => 'No baby weight data to chart.';

  @override
  String get emDash => '—';

  @override
  String get tabHome => 'Home';

  @override
  String get tabHistory => 'History';

  @override
  String get tabStats => 'Stats';

  @override
  String get tabNotes => 'Notes';

  @override
  String get addNote => 'Add note';

  @override
  String get noNotesToday => 'No notes today';

  @override
  String get noteHint => 'Write a note';

  @override
  String get linkTo => 'Link to';

  @override
  String get lastFeeding => 'Last feeding';

  @override
  String get lastSleep => 'Last sleep';

  @override
  String get noneLink => 'None';

  @override
  String get saveNote => 'Save note';

  @override
  String get daily => 'Daily';

  @override
  String get weekly => 'Weekly';

  @override
  String get monthly => 'Monthly';

  @override
  String get periodTotals => 'Period totals';

  @override
  String get periodAverages => 'Period averages';

  @override
  String get medianFeedingInterval => 'Median interval between feedings';

  @override
  String gramsPerWeek(String grams) {
    return '$grams g/week';
  }

  @override
  String get trendLabel => 'Trend';

  @override
  String get trendRising => 'Rising';

  @override
  String get trendFalling => 'Falling';

  @override
  String get trendStable => 'Stable';

  @override
  String get trendUnknown => 'Unknown';

  @override
  String get motherWeight => 'Mother weight';

  @override
  String motherDelta(String kg) {
    return '$kg kg';
  }

  @override
  String get sleepHoursChart => 'Sleep hours';

  @override
  String get feedingCountChart => 'Feeding count';

  @override
  String get babyWeightChart => 'Baby weight';

  @override
  String get motherWeightChart => 'Mother weight';

  @override
  String get nextFeeding => 'Next feeding';

  @override
  String get nextSleep => 'Next sleep';

  @override
  String usuallyIn(String duration) {
    return 'Usually in ~$duration';
  }

  @override
  String roughlyIn(String duration) {
    return 'Roughly in ~$duration';
  }

  @override
  String get notEnoughData => 'Not enough data';

  @override
  String get emptyHistoryHint =>
      'Nothing logged today. Use the Home buttons to add an entry.';

  @override
  String get emptyStatsHint => 'Not enough data for this period.';

  @override
  String get emptyNotesHint => 'No notes for this day.';

  @override
  String get emptyChartHint => 'No data to chart.';

  @override
  String get notesTitle => 'Notes';

  @override
  String get noteDate => 'Date';

  @override
  String get overdueNow => 'Overdue now';

  @override
  String get errorNoteEmpty => 'Enter a note';

  @override
  String get edit => 'Edit';

  @override
  String get cancel => 'Cancel';

  @override
  String get time => 'Time';

  @override
  String get editEntry => 'Edit entry';

  @override
  String get dateAndTime => 'Date and time';

  @override
  String get health => 'Health';

  @override
  String get symptom => 'Symptom';

  @override
  String get medication => 'Medication';

  @override
  String get symptoms => 'Symptoms';

  @override
  String get medications => 'Medications';

  @override
  String get fever => 'Fever';

  @override
  String get colic => 'Colic';

  @override
  String get otherSymptom => 'Other';

  @override
  String get temperatureC => 'Temperature (°C)';

  @override
  String get dose => 'Dose';

  @override
  String get unitMl => 'ml';

  @override
  String get unitMg => 'mg';

  @override
  String get unitDrops => 'drops';

  @override
  String get reason => 'Reason';

  @override
  String get nextDoseOptional => 'Next dose (optional)';

  @override
  String get addSymptom => 'Add symptom';

  @override
  String get addMedication => 'Add medication';

  @override
  String hoursSinceLastFeeding(String hours) {
    return 'It has been $hours since the last feeding';
  }

  @override
  String get timeToWeighBaby => 'Time to weigh the baby';

  @override
  String get medicationDue => 'Medication due';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get snooze => 'Snooze';

  @override
  String get snoozeThirtyMin => 'Snooze 30 min';

  @override
  String get reminders => 'Reminders';

  @override
  String get reminderSettings => 'Reminder settings';

  @override
  String get feedingReminder => 'Feeding reminder';

  @override
  String get feedingReminderHours => 'Feeding reminder after (hours)';

  @override
  String get weighReminder => 'Weigh reminder';

  @override
  String get weighReminderDays => 'Weigh reminder after (days)';

  @override
  String get enableNotifications => 'Local notifications';

  @override
  String get quietHours => 'Quiet hours (22:00–07:00)';

  @override
  String aroundTime(String time) {
    return 'Around $time';
  }

  @override
  String get emptyHealthHint => 'No symptoms or medications this day.';

  @override
  String get delete => 'Delete';

  @override
  String get confirmDelete => 'Delete this entry?';

  @override
  String get errorMedicationName => 'Enter a medication name';

  @override
  String get errorDose => 'Enter a dose greater than 0';

  @override
  String get errorTemperature => 'Enter a temperature';

  @override
  String hoursValue(String hours) {
    return '$hours h';
  }

  @override
  String daysValue(String days) {
    return '$days days';
  }

  @override
  String get medicationName => 'Name';

  @override
  String get unit => 'Unit';

  @override
  String get setNextDose => 'Set next dose';

  @override
  String get clearNextDose => 'Clear next dose';
}
