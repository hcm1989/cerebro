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
  String get tabMore => 'More';

  @override
  String get noteLabel => 'Note';

  @override
  String get moreSectionBaby => 'Baby';

  @override
  String get moreSectionMother => 'Mother';

  @override
  String get moreSectionAccount => 'Account';

  @override
  String sleepStatusLate(String time) {
    return 'Late · due $time';
  }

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
  String get periodDay => 'Day';

  @override
  String get periodWeek => 'Week';

  @override
  String get periodMonth => 'Month';

  @override
  String get tapBarHint => 'Tap a bar';

  @override
  String get noData => 'No data';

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
  String get sleepChartSubtitle => 'hours per day';

  @override
  String get feedingChartSubtitle => 'per day';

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

  @override
  String get overdueFeeding => 'Feeding overdue';

  @override
  String get overdueSleep => 'Sleep overdue';

  @override
  String inAbout(String duration) {
    return 'In $duration';
  }

  @override
  String overdueAbout(String duration) {
    return 'Overdue by about $duration';
  }

  @override
  String expectedAtTime(String time) {
    return 'Expected at $time';
  }

  @override
  String nextCycleAround(String time) {
    return 'Next cycle around $time';
  }

  @override
  String get emptyRecordsThisDay => 'No records on this day';

  @override
  String get selectDay => 'Select day';

  @override
  String get babyProfile => 'Baby profile';

  @override
  String get babyName => 'Name';

  @override
  String get birthDate => 'Date of birth';

  @override
  String get sex => 'Sex';

  @override
  String get sexUnspecified => 'Unspecified';

  @override
  String get sexMale => 'Boy';

  @override
  String get sexFemale => 'Girl';

  @override
  String get dueDateOptional => 'Due date (optional)';

  @override
  String get gestationalWeeksOptional =>
      'Gestational age at birth in weeks (optional)';

  @override
  String get setDueDate => 'Set due date';

  @override
  String get clearDueDate => 'Clear due date';

  @override
  String get addBabyProfile => 'Add baby profile';

  @override
  String get editBabyProfile => 'Edit baby profile';

  @override
  String get errorBirthDateRequired => 'Enter the date of birth';

  @override
  String get errorBirthDateFuture => 'Date of birth cannot be in the future';

  @override
  String get errorGestationalWeeks =>
      'Enter gestational age between 22 and 44 weeks';

  @override
  String get ageLabel => 'Age';

  @override
  String get correctedAgeLabel => 'Corrected age';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String weeksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '1 week',
    );
    return '$_temp0';
  }

  @override
  String monthsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String ageJoined(String first, String second) {
    return '$first and $second';
  }

  @override
  String ageBeforeTerm(String age) {
    return 'Before term ($age)';
  }

  @override
  String babyThisPattern(String duration) {
    return 'This baby\'s pattern: $duration';
  }

  @override
  String typicalForAge(String duration) {
    return 'Typical range for this age: $duration';
  }

  @override
  String typicalDailySleep(String duration) {
    return 'Typical daily sleep for this age: $duration';
  }

  @override
  String get notMedicalAdvice => 'Approximate values, not medical advice.';

  @override
  String get growthNeedsBirthDate =>
      'Add the baby\'s date of birth to interpret growth by age.';

  @override
  String get onboardingBabyHint =>
      'Add your baby\'s date of birth to show age and improve feeding and sleep estimates.';

  @override
  String get profile => 'Profile';

  @override
  String get growth => 'Growth';

  @override
  String get milestones => 'Milestones';

  @override
  String get vaccines => 'Vaccines';

  @override
  String get appointments => 'Appointments';

  @override
  String get vaccinesAndAppointments => 'Vaccines and appointments';

  @override
  String get height => 'Height';

  @override
  String centimetres(String cm) {
    return '$cm cm';
  }

  @override
  String get addMilestone => 'Add milestone';

  @override
  String get addVaccine => 'Add vaccine';

  @override
  String get addAppointment => 'Add appointment';

  @override
  String get markGiven => 'Mark as given';

  @override
  String givenOn(String date) {
    return 'Given on $date';
  }

  @override
  String get scheduled => 'Scheduled';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get place => 'Place';

  @override
  String get reminderOn => 'Reminder';

  @override
  String get reminderTime => 'Reminder time';

  @override
  String get reminderDailyHint => 'Notification every day at this time';

  @override
  String get notificationPermissionDenied =>
      'Notifications are off. Enable them in system settings to get a daily reminder.';

  @override
  String get photo => 'Photo';

  @override
  String get takePhoto => 'Camera';

  @override
  String get pickPhoto => 'Gallery';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get categoryMotor => 'Motor';

  @override
  String get categorySocial => 'Social';

  @override
  String get categoryLanguage => 'Language';

  @override
  String get breakfast => 'Breakfast';

  @override
  String get lunch => 'Lunch';

  @override
  String get dinner => 'Dinner';

  @override
  String get snack => 'Snack';

  @override
  String get kcalOptional => 'kcal (optional)';

  @override
  String dailyKcal(int kcal) {
    return '$kcal kcal today';
  }

  @override
  String get percentile => 'Percentile';

  @override
  String get defineBirthDate => 'Set the date of birth';

  @override
  String get emptyMilestones => 'No milestones yet.';

  @override
  String get emptyCare => 'No vaccines or appointments.';

  @override
  String get emptyGrowth => 'No growth measurements yet.';

  @override
  String get emptyMother => 'No meals, water, walks, or sleep logged today.';

  @override
  String get latestMilestone => 'Latest milestone';

  @override
  String get nextCare => 'Next care';

  @override
  String get suggestedMilestoneSmile => 'First smile';

  @override
  String get suggestedMilestoneSit => 'Sat up';

  @override
  String get suggestedMilestoneCrawl => 'Crawled';

  @override
  String get suggestedMilestoneWalk => 'Walked';

  @override
  String get suggestedMilestoneWord => 'First word';

  @override
  String get errorHeight => 'Enter a height greater than 0';

  @override
  String get errorMeal => 'Enter a description';

  @override
  String get title => 'Title';

  @override
  String get errorTitle => 'Enter a title';

  @override
  String get errorPhoto => 'Could not save the photo';

  @override
  String get errorVaccineName => 'Enter a vaccine name';

  @override
  String get errorAppointmentTitle => 'Enter an appointment title';

  @override
  String get addMeal => 'Add meal';

  @override
  String get heightCm => 'Height (cm)';

  @override
  String get description => 'Description';

  @override
  String statTotal(String value) {
    return 'Total: $value';
  }

  @override
  String sleepTimeRange(String start, String end) {
    return '$start–$end';
  }

  @override
  String get dayTotals => 'Totals';

  @override
  String get dayAverages => 'Averages';

  @override
  String get averageFeedingDuration => 'Average feeding duration';

  @override
  String get averageFeedingQuantity => 'Average feeding amount';

  @override
  String get walk => 'Walk';

  @override
  String get startWalk => 'Start walk';

  @override
  String get continueWalk => 'Continue walk';

  @override
  String get logWalk => 'Log walk';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get finish => 'Finish';

  @override
  String get discard => 'Discard';

  @override
  String get distanceKm => 'Distance (km)';

  @override
  String get hintKm => 'km';

  @override
  String kilometers(String km) {
    return '$km km';
  }

  @override
  String get walkSourceGps => 'GPS';

  @override
  String get walkSourceManual => 'Manual';

  @override
  String get trackingActive => 'Recording';

  @override
  String get trackingPaused => 'Paused';

  @override
  String get locationPermissionDenied =>
      'Location access is needed to measure the walk. You can allow it in Settings, or log the distance by hand.';

  @override
  String get locationDisabled =>
      'Turn on location services to measure the walk, or log the distance by hand.';

  @override
  String get enterManually => 'Log by hand';

  @override
  String get confirmSaveWalk => 'Save this walk?';

  @override
  String get walkRecovered =>
      'A previous walk was restored. Resume or finish it.';

  @override
  String get walkDraftLost => 'The previous walk could not be restored.';

  @override
  String get errorDistanceKm => 'Enter a distance in km';

  @override
  String todayWalkKm(String km) {
    return '$km km walked today';
  }

  @override
  String get motherSleep => 'Mother sleep';

  @override
  String get sleepingNow => 'Sleeping';

  @override
  String get wakeUp => 'Wake up';

  @override
  String get logMotherSleep => 'Log sleep';

  @override
  String get qualityBad => 'Poor';

  @override
  String get qualityOk => 'OK';

  @override
  String get qualityGood => 'Good';

  @override
  String lastNightSleep(String duration) {
    return 'Last night · $duration';
  }

  @override
  String todayMotherSleep(String duration) {
    return 'Today · $duration';
  }

  @override
  String typicalBedtime(String time) {
    return 'Usually falls asleep around $time';
  }

  @override
  String get averageMotherSleepDuration => 'Average mother sleep duration';

  @override
  String get motherSleepHoursChart => 'Mother sleep hours';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Sign up';

  @override
  String get signOut => 'Sign out';

  @override
  String get welcomeTitle => 'Welcome to Cerebro';

  @override
  String get welcomeSubtitle =>
      'Track feeding, sleep, and more. Sign in to share with family, or continue on this device only.';

  @override
  String get continueLocal => 'Continue without an account';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get createAccount => 'Create account';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get family => 'Family';

  @override
  String get createFamily => 'Create family';

  @override
  String get joinFamily => 'Join family';

  @override
  String get inviteCode => 'Invite code';

  @override
  String get copyCode => 'Copy code';

  @override
  String get members => 'Members';

  @override
  String get owner => 'Owner';

  @override
  String get removeMember => 'Remove member';

  @override
  String get youLabel => 'You';

  @override
  String get syncSynced => 'Synced';

  @override
  String get syncSyncing => 'Syncing...';

  @override
  String get syncOffline => 'Offline (local)';

  @override
  String get account => 'Account';

  @override
  String get displayName => 'Display name';

  @override
  String get errorAuth => 'Could not sign in. Check email and password.';

  @override
  String get errorInvite => 'Invalid invite code';

  @override
  String get familyHint =>
      'Create a family or join with an invite code to sync with other caregivers.';

  @override
  String get familyMember => 'Member';

  @override
  String get errorNotConfigured =>
      'Supabase is not configured. Continue on this device only.';

  @override
  String get errorFamilySignIn => 'Sign in to create or join a family.';

  @override
  String get errorFamilyPermission => 'Only the owner can remove members.';

  @override
  String get errorAlreadyInFamily => 'Already in a family.';

  @override
  String get errorFamilyUpdate => 'Could not update the family.';

  @override
  String get errorSignOut => 'Could not sign out.';

  @override
  String get codeCopied => 'Code copied.';

  @override
  String get accountLocalHint =>
      'Using this device only. Sign in to share with family.';

  @override
  String get familyAskOwner => 'Ask the family owner for the invite code.';

  @override
  String get stock => 'Stock';

  @override
  String get diapersStock => 'Diapers';

  @override
  String get wipesStock => 'Wipes';

  @override
  String get stockLow => 'Low stock';

  @override
  String get stockEmpty => 'Stock is not set yet';

  @override
  String get setStock => 'Set stock';

  @override
  String get addPack => '+ Pack';

  @override
  String get adjustStock => 'Adjust';

  @override
  String get deductFromStock => 'Deduct from stock';

  @override
  String get usedWipes => 'Wipes';

  @override
  String get packAmount => 'Pack quantity';

  @override
  String get initialStock => 'Quantity';
}
