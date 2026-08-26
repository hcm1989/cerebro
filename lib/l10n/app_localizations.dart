import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
    Locale('pt', 'PT'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Cerebro'**
  String get appTitle;

  /// No description provided for @themeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Theme: {mode}'**
  String themeTooltip(String mode);

  /// No description provided for @themeModeSystem.
  ///
  /// In en, this message translates to:
  /// **'system'**
  String get themeModeSystem;

  /// No description provided for @themeModeLight.
  ///
  /// In en, this message translates to:
  /// **'light'**
  String get themeModeLight;

  /// No description provided for @themeModeDark.
  ///
  /// In en, this message translates to:
  /// **'dark'**
  String get themeModeDark;

  /// No description provided for @nightModeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Night mode'**
  String get nightModeTooltip;

  /// No description provided for @languageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTooltip;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languagePortuguesePortugal.
  ///
  /// In en, this message translates to:
  /// **'Português (Portugal)'**
  String get languagePortuguesePortugal;

  /// No description provided for @feeding.
  ///
  /// In en, this message translates to:
  /// **'Feeding'**
  String get feeding;

  /// No description provided for @sleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get sleep;

  /// No description provided for @diaper.
  ///
  /// In en, this message translates to:
  /// **'Diaper'**
  String get diaper;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weight;

  /// No description provided for @water.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get water;

  /// No description provided for @todaysHistory.
  ///
  /// In en, this message translates to:
  /// **'Today\'s history'**
  String get todaysHistory;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @nothingLoggedYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged yet today'**
  String get nothingLoggedYet;

  /// No description provided for @feedings.
  ///
  /// In en, this message translates to:
  /// **'Feedings'**
  String get feedings;

  /// No description provided for @diapers.
  ///
  /// In en, this message translates to:
  /// **'Diapers'**
  String get diapers;

  /// No description provided for @baby.
  ///
  /// In en, this message translates to:
  /// **'Baby'**
  String get baby;

  /// No description provided for @milliliters.
  ///
  /// In en, this message translates to:
  /// **'{ml} ml'**
  String milliliters(int ml);

  /// No description provided for @kilograms.
  ///
  /// In en, this message translates to:
  /// **'{kg} kg'**
  String kilograms(String kg);

  /// No description provided for @kind.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get kind;

  /// No description provided for @breast.
  ///
  /// In en, this message translates to:
  /// **'Breast'**
  String get breast;

  /// No description provided for @bottle.
  ///
  /// In en, this message translates to:
  /// **'Bottle'**
  String get bottle;

  /// No description provided for @side.
  ///
  /// In en, this message translates to:
  /// **'Side'**
  String get side;

  /// No description provided for @left.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get left;

  /// No description provided for @right.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get right;

  /// No description provided for @both.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get both;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @minutesValue.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesValue(int minutes);

  /// No description provided for @minusFiveMin.
  ///
  /// In en, this message translates to:
  /// **'−5 min'**
  String get minusFiveMin;

  /// No description provided for @plusFiveMin.
  ///
  /// In en, this message translates to:
  /// **'+5 min'**
  String get plusFiveMin;

  /// No description provided for @amountMl.
  ///
  /// In en, this message translates to:
  /// **'Amount (ml)'**
  String get amountMl;

  /// No description provided for @amountMlOptional.
  ///
  /// In en, this message translates to:
  /// **'Amount (ml, optional)'**
  String get amountMlOptional;

  /// No description provided for @hintMl.
  ///
  /// In en, this message translates to:
  /// **'ml'**
  String get hintMl;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @errorAmountMl.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than 0 ml'**
  String get errorAmountMl;

  /// No description provided for @inProgressSince.
  ///
  /// In en, this message translates to:
  /// **'In progress since {time}'**
  String inProgressSince(String time);

  /// No description provided for @endNow.
  ///
  /// In en, this message translates to:
  /// **'End now'**
  String get endNow;

  /// No description provided for @startNow.
  ///
  /// In en, this message translates to:
  /// **'Start now'**
  String get startNow;

  /// No description provided for @logCompletedSleep.
  ///
  /// In en, this message translates to:
  /// **'Log a completed sleep'**
  String get logCompletedSleep;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @end.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get end;

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get now;

  /// No description provided for @minusFifteenMin.
  ///
  /// In en, this message translates to:
  /// **'−15 min'**
  String get minusFifteenMin;

  /// No description provided for @minusThirtyMin.
  ///
  /// In en, this message translates to:
  /// **'−30 min'**
  String get minusThirtyMin;

  /// No description provided for @minusOneHour.
  ///
  /// In en, this message translates to:
  /// **'−1 h'**
  String get minusOneHour;

  /// No description provided for @qualityOptional.
  ///
  /// In en, this message translates to:
  /// **'Quality (optional)'**
  String get qualityOptional;

  /// No description provided for @errorEndAfterStart.
  ///
  /// In en, this message translates to:
  /// **'End must be after start'**
  String get errorEndAfterStart;

  /// No description provided for @tapToSaveNow.
  ///
  /// In en, this message translates to:
  /// **'Tap to save now'**
  String get tapToSaveNow;

  /// No description provided for @wet.
  ///
  /// In en, this message translates to:
  /// **'Wet'**
  String get wet;

  /// No description provided for @dirty.
  ///
  /// In en, this message translates to:
  /// **'Dirty'**
  String get dirty;

  /// No description provided for @wetAndDirty.
  ///
  /// In en, this message translates to:
  /// **'Wet and dirty'**
  String get wetAndDirty;

  /// No description provided for @subject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get subject;

  /// No description provided for @mother.
  ///
  /// In en, this message translates to:
  /// **'Mother'**
  String get mother;

  /// No description provided for @weightKg.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get weightKg;

  /// No description provided for @hintKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get hintKg;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @errorWeightKg.
  ///
  /// In en, this message translates to:
  /// **'Enter a weight in kg'**
  String get errorWeightKg;

  /// No description provided for @quickAdd.
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get quickAdd;

  /// No description provided for @customAmountMl.
  ///
  /// In en, this message translates to:
  /// **'Custom amount (ml)'**
  String get customAmountMl;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @noEntriesToday.
  ///
  /// In en, this message translates to:
  /// **'No entries yet today.'**
  String get noEntriesToday;

  /// No description provided for @inProgressDuration.
  ///
  /// In en, this message translates to:
  /// **'In progress · {duration}'**
  String inProgressDuration(String duration);

  /// No description provided for @weightSubjectValue.
  ///
  /// In en, this message translates to:
  /// **'{subject} {kg} kg'**
  String weightSubjectValue(String subject, String kg);

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get stats;

  /// No description provided for @dailyTotals.
  ///
  /// In en, this message translates to:
  /// **'Daily totals'**
  String get dailyTotals;

  /// No description provided for @averagesSevenDays.
  ///
  /// In en, this message translates to:
  /// **'Averages (7 days)'**
  String get averagesSevenDays;

  /// No description provided for @averageSleepDuration.
  ///
  /// In en, this message translates to:
  /// **'Average sleep duration'**
  String get averageSleepDuration;

  /// No description provided for @averageFeedingInterval.
  ///
  /// In en, this message translates to:
  /// **'Average interval between feedings'**
  String get averageFeedingInterval;

  /// No description provided for @needTwoBabyWeights.
  ///
  /// In en, this message translates to:
  /// **'Need at least two baby weight entries.'**
  String get needTwoBabyWeights;

  /// No description provided for @overallGain.
  ///
  /// In en, this message translates to:
  /// **'Overall gain'**
  String get overallGain;

  /// No description provided for @weeklyGain.
  ///
  /// In en, this message translates to:
  /// **'Weekly gain'**
  String get weeklyGain;

  /// No description provided for @lastIntervalGain.
  ///
  /// In en, this message translates to:
  /// **'Last interval gain'**
  String get lastIntervalGain;

  /// No description provided for @gramsPerDay.
  ///
  /// In en, this message translates to:
  /// **'{grams} g/day'**
  String gramsPerDay(String grams);

  /// No description provided for @noBabyWeightChart.
  ///
  /// In en, this message translates to:
  /// **'No baby weight data to chart.'**
  String get noBabyWeightChart;

  /// No description provided for @emDash.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get emDash;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get tabHistory;

  /// No description provided for @tabStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get tabStats;

  /// No description provided for @tabNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get tabNotes;

  /// No description provided for @addNote.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get addNote;

  /// No description provided for @noNotesToday.
  ///
  /// In en, this message translates to:
  /// **'No notes today'**
  String get noNotesToday;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'Write a note'**
  String get noteHint;

  /// No description provided for @linkTo.
  ///
  /// In en, this message translates to:
  /// **'Link to'**
  String get linkTo;

  /// No description provided for @lastFeeding.
  ///
  /// In en, this message translates to:
  /// **'Last feeding'**
  String get lastFeeding;

  /// No description provided for @lastSleep.
  ///
  /// In en, this message translates to:
  /// **'Last sleep'**
  String get lastSleep;

  /// No description provided for @noneLink.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noneLink;

  /// No description provided for @saveNote.
  ///
  /// In en, this message translates to:
  /// **'Save note'**
  String get saveNote;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @periodTotals.
  ///
  /// In en, this message translates to:
  /// **'Period totals'**
  String get periodTotals;

  /// No description provided for @periodAverages.
  ///
  /// In en, this message translates to:
  /// **'Period averages'**
  String get periodAverages;

  /// No description provided for @medianFeedingInterval.
  ///
  /// In en, this message translates to:
  /// **'Median interval between feedings'**
  String get medianFeedingInterval;

  /// No description provided for @gramsPerWeek.
  ///
  /// In en, this message translates to:
  /// **'{grams} g/week'**
  String gramsPerWeek(String grams);

  /// No description provided for @trendLabel.
  ///
  /// In en, this message translates to:
  /// **'Trend'**
  String get trendLabel;

  /// No description provided for @trendRising.
  ///
  /// In en, this message translates to:
  /// **'Rising'**
  String get trendRising;

  /// No description provided for @trendFalling.
  ///
  /// In en, this message translates to:
  /// **'Falling'**
  String get trendFalling;

  /// No description provided for @trendStable.
  ///
  /// In en, this message translates to:
  /// **'Stable'**
  String get trendStable;

  /// No description provided for @trendUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get trendUnknown;

  /// No description provided for @motherWeight.
  ///
  /// In en, this message translates to:
  /// **'Mother weight'**
  String get motherWeight;

  /// No description provided for @motherDelta.
  ///
  /// In en, this message translates to:
  /// **'{kg} kg'**
  String motherDelta(String kg);

  /// No description provided for @sleepHoursChart.
  ///
  /// In en, this message translates to:
  /// **'Sleep hours'**
  String get sleepHoursChart;

  /// No description provided for @feedingCountChart.
  ///
  /// In en, this message translates to:
  /// **'Feeding count'**
  String get feedingCountChart;

  /// No description provided for @babyWeightChart.
  ///
  /// In en, this message translates to:
  /// **'Baby weight'**
  String get babyWeightChart;

  /// No description provided for @motherWeightChart.
  ///
  /// In en, this message translates to:
  /// **'Mother weight'**
  String get motherWeightChart;

  /// No description provided for @nextFeeding.
  ///
  /// In en, this message translates to:
  /// **'Next feeding'**
  String get nextFeeding;

  /// No description provided for @nextSleep.
  ///
  /// In en, this message translates to:
  /// **'Next sleep'**
  String get nextSleep;

  /// No description provided for @usuallyIn.
  ///
  /// In en, this message translates to:
  /// **'Usually in ~{duration}'**
  String usuallyIn(String duration);

  /// No description provided for @roughlyIn.
  ///
  /// In en, this message translates to:
  /// **'Roughly in ~{duration}'**
  String roughlyIn(String duration);

  /// No description provided for @notEnoughData.
  ///
  /// In en, this message translates to:
  /// **'Not enough data'**
  String get notEnoughData;

  /// No description provided for @emptyHistoryHint.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged today. Use the Home buttons to add an entry.'**
  String get emptyHistoryHint;

  /// No description provided for @emptyStatsHint.
  ///
  /// In en, this message translates to:
  /// **'Not enough data for this period.'**
  String get emptyStatsHint;

  /// No description provided for @emptyNotesHint.
  ///
  /// In en, this message translates to:
  /// **'No notes for this day.'**
  String get emptyNotesHint;

  /// No description provided for @emptyChartHint.
  ///
  /// In en, this message translates to:
  /// **'No data to chart.'**
  String get emptyChartHint;

  /// No description provided for @notesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesTitle;

  /// No description provided for @noteDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get noteDate;

  /// No description provided for @overdueNow.
  ///
  /// In en, this message translates to:
  /// **'Overdue now'**
  String get overdueNow;

  /// No description provided for @errorNoteEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a note'**
  String get errorNoteEmpty;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get editEntry;

  /// No description provided for @dateAndTime.
  ///
  /// In en, this message translates to:
  /// **'Date and time'**
  String get dateAndTime;

  /// No description provided for @health.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get health;

  /// No description provided for @symptom.
  ///
  /// In en, this message translates to:
  /// **'Symptom'**
  String get symptom;

  /// No description provided for @medication.
  ///
  /// In en, this message translates to:
  /// **'Medication'**
  String get medication;

  /// No description provided for @symptoms.
  ///
  /// In en, this message translates to:
  /// **'Symptoms'**
  String get symptoms;

  /// No description provided for @medications.
  ///
  /// In en, this message translates to:
  /// **'Medications'**
  String get medications;

  /// No description provided for @fever.
  ///
  /// In en, this message translates to:
  /// **'Fever'**
  String get fever;

  /// No description provided for @colic.
  ///
  /// In en, this message translates to:
  /// **'Colic'**
  String get colic;

  /// No description provided for @otherSymptom.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get otherSymptom;

  /// No description provided for @temperatureC.
  ///
  /// In en, this message translates to:
  /// **'Temperature (°C)'**
  String get temperatureC;

  /// No description provided for @dose.
  ///
  /// In en, this message translates to:
  /// **'Dose'**
  String get dose;

  /// No description provided for @unitMl.
  ///
  /// In en, this message translates to:
  /// **'ml'**
  String get unitMl;

  /// No description provided for @unitMg.
  ///
  /// In en, this message translates to:
  /// **'mg'**
  String get unitMg;

  /// No description provided for @unitDrops.
  ///
  /// In en, this message translates to:
  /// **'drops'**
  String get unitDrops;

  /// No description provided for @reason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reason;

  /// No description provided for @nextDoseOptional.
  ///
  /// In en, this message translates to:
  /// **'Next dose (optional)'**
  String get nextDoseOptional;

  /// No description provided for @addSymptom.
  ///
  /// In en, this message translates to:
  /// **'Add symptom'**
  String get addSymptom;

  /// No description provided for @addMedication.
  ///
  /// In en, this message translates to:
  /// **'Add medication'**
  String get addMedication;

  /// No description provided for @hoursSinceLastFeeding.
  ///
  /// In en, this message translates to:
  /// **'It has been {hours} since the last feeding'**
  String hoursSinceLastFeeding(String hours);

  /// No description provided for @timeToWeighBaby.
  ///
  /// In en, this message translates to:
  /// **'Time to weigh the baby'**
  String get timeToWeighBaby;

  /// No description provided for @medicationDue.
  ///
  /// In en, this message translates to:
  /// **'Medication due'**
  String get medicationDue;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @snooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze'**
  String get snooze;

  /// No description provided for @snoozeThirtyMin.
  ///
  /// In en, this message translates to:
  /// **'Snooze 30 min'**
  String get snoozeThirtyMin;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @reminderSettings.
  ///
  /// In en, this message translates to:
  /// **'Reminder settings'**
  String get reminderSettings;

  /// No description provided for @feedingReminder.
  ///
  /// In en, this message translates to:
  /// **'Feeding reminder'**
  String get feedingReminder;

  /// No description provided for @feedingReminderHours.
  ///
  /// In en, this message translates to:
  /// **'Feeding reminder after (hours)'**
  String get feedingReminderHours;

  /// No description provided for @weighReminder.
  ///
  /// In en, this message translates to:
  /// **'Weigh reminder'**
  String get weighReminder;

  /// No description provided for @weighReminderDays.
  ///
  /// In en, this message translates to:
  /// **'Weigh reminder after (days)'**
  String get weighReminderDays;

  /// No description provided for @enableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Local notifications'**
  String get enableNotifications;

  /// No description provided for @quietHours.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours (22:00–07:00)'**
  String get quietHours;

  /// No description provided for @aroundTime.
  ///
  /// In en, this message translates to:
  /// **'Around {time}'**
  String aroundTime(String time);

  /// No description provided for @emptyHealthHint.
  ///
  /// In en, this message translates to:
  /// **'No symptoms or medications this day.'**
  String get emptyHealthHint;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get confirmDelete;

  /// No description provided for @errorMedicationName.
  ///
  /// In en, this message translates to:
  /// **'Enter a medication name'**
  String get errorMedicationName;

  /// No description provided for @errorDose.
  ///
  /// In en, this message translates to:
  /// **'Enter a dose greater than 0'**
  String get errorDose;

  /// No description provided for @errorTemperature.
  ///
  /// In en, this message translates to:
  /// **'Enter a temperature'**
  String get errorTemperature;

  /// No description provided for @hoursValue.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String hoursValue(String hours);

  /// No description provided for @daysValue.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String daysValue(String days);

  /// No description provided for @medicationName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get medicationName;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @setNextDose.
  ///
  /// In en, this message translates to:
  /// **'Set next dose'**
  String get setNextDose;

  /// No description provided for @clearNextDose.
  ///
  /// In en, this message translates to:
  /// **'Clear next dose'**
  String get clearNextDose;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'PT':
            return AppLocalizationsPtPt();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
