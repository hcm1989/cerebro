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

  /// No description provided for @soup.
  ///
  /// In en, this message translates to:
  /// **'Soup'**
  String get soup;

  /// No description provided for @soupHint.
  ///
  /// In en, this message translates to:
  /// **'Example: vegetable puree, 150–180 ml.'**
  String get soupHint;

  /// No description provided for @fruit.
  ///
  /// In en, this message translates to:
  /// **'Fruit'**
  String get fruit;

  /// No description provided for @fruitApple.
  ///
  /// In en, this message translates to:
  /// **'Apple'**
  String get fruitApple;

  /// No description provided for @fruitPear.
  ///
  /// In en, this message translates to:
  /// **'Pear'**
  String get fruitPear;

  /// No description provided for @fruitBanana.
  ///
  /// In en, this message translates to:
  /// **'Banana'**
  String get fruitBanana;

  /// No description provided for @fruitHint.
  ///
  /// In en, this message translates to:
  /// **'Example: grated raw fruit, 1–2 pieces, after soup.'**
  String get fruitHint;

  /// No description provided for @fruitPieces.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 piece} other{{count} pieces}}'**
  String fruitPieces(int count);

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

  /// No description provided for @tabMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get tabMore;

  /// No description provided for @noteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get noteLabel;

  /// No description provided for @moreSectionBaby.
  ///
  /// In en, this message translates to:
  /// **'Baby'**
  String get moreSectionBaby;

  /// No description provided for @moreSectionMother.
  ///
  /// In en, this message translates to:
  /// **'Mother'**
  String get moreSectionMother;

  /// No description provided for @moreSectionAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get moreSectionAccount;

  /// No description provided for @sleepStatusLate.
  ///
  /// In en, this message translates to:
  /// **'Late · due {time}'**
  String sleepStatusLate(String time);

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

  /// No description provided for @periodDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get periodDay;

  /// No description provided for @periodWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get periodMonth;

  /// No description provided for @tapBarHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a bar'**
  String get tapBarHint;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get noData;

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

  /// No description provided for @sleepChartSubtitle.
  ///
  /// In en, this message translates to:
  /// **'hours per day'**
  String get sleepChartSubtitle;

  /// No description provided for @feedingChartSubtitle.
  ///
  /// In en, this message translates to:
  /// **'per day'**
  String get feedingChartSubtitle;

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
  /// **'{hours} since last feed'**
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

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get settingsNight;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @notifyAfter.
  ///
  /// In en, this message translates to:
  /// **'Notify after'**
  String get notifyAfter;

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
  /// **'Phone notifications'**
  String get enableNotifications;

  /// No description provided for @monthiversary.
  ///
  /// In en, this message translates to:
  /// **'Monthiversary'**
  String get monthiversary;

  /// No description provided for @birthdayReminder.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get birthdayReminder;

  /// No description provided for @birthdayTitle.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s birthday'**
  String birthdayTitle(String name);

  /// No description provided for @birthdayBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Turns 1 today} other{Turns {count} today}}'**
  String birthdayBody(int count);

  /// No description provided for @monthiversaryBody.
  ///
  /// In en, this message translates to:
  /// **'{name} turns {count, plural, =1{1 month today} other{{count} months today}}'**
  String monthiversaryBody(String name, int count);

  /// No description provided for @homeBirthday.
  ///
  /// In en, this message translates to:
  /// **'Birthday — {count, plural, =1{1 year} other{{count} years}}'**
  String homeBirthday(int count);

  /// No description provided for @homeMonthiversary.
  ///
  /// In en, this message translates to:
  /// **'{name} turns {count, plural, =1{1 month today} other{{count} months today}}'**
  String homeMonthiversary(String name, int count);

  /// No description provided for @nextMonthiversary.
  ///
  /// In en, this message translates to:
  /// **'Next monthiversary {date}'**
  String nextMonthiversary(String date);

  /// No description provided for @quietHours.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get quietHours;

  /// No description provided for @quietHoursAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get quietHoursAuto;

  /// No description provided for @quietHoursManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get quietHoursManual;

  /// No description provided for @suppressNightFeedingReminders.
  ///
  /// In en, this message translates to:
  /// **'Don\'t remind feeds during night sleep'**
  String get suppressNightFeedingReminders;

  /// No description provided for @hiddenFeedingNightWindow.
  ///
  /// In en, this message translates to:
  /// **'Hidden: night window'**
  String get hiddenFeedingNightWindow;

  /// No description provided for @hiddenFeedingNightSleep.
  ///
  /// In en, this message translates to:
  /// **'Hidden: night sleep'**
  String get hiddenFeedingNightSleep;

  /// No description provided for @hiddenFeedingSnoozed.
  ///
  /// In en, this message translates to:
  /// **'Hidden: snoozed'**
  String get hiddenFeedingSnoozed;

  /// No description provided for @hiddenFeedingDismissed.
  ///
  /// In en, this message translates to:
  /// **'Hidden: dismissed'**
  String get hiddenFeedingDismissed;

  /// No description provided for @hiddenFeedingLastFeed.
  ///
  /// In en, this message translates to:
  /// **'Hidden: last feed {hours} ago'**
  String hiddenFeedingLastFeed(String hours);

  /// No description provided for @currentSleepPattern.
  ///
  /// In en, this message translates to:
  /// **'Pattern {start}–{end}'**
  String currentSleepPattern(String start, String end);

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

  /// No description provided for @overdueFeeding.
  ///
  /// In en, this message translates to:
  /// **'Feeding overdue'**
  String get overdueFeeding;

  /// No description provided for @overdueSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep overdue'**
  String get overdueSleep;

  /// No description provided for @inAbout.
  ///
  /// In en, this message translates to:
  /// **'In {duration}'**
  String inAbout(String duration);

  /// No description provided for @overdueAbout.
  ///
  /// In en, this message translates to:
  /// **'Overdue by about {duration}'**
  String overdueAbout(String duration);

  /// No description provided for @expectedAtTime.
  ///
  /// In en, this message translates to:
  /// **'Expected at {time}'**
  String expectedAtTime(String time);

  /// No description provided for @nextCycleAround.
  ///
  /// In en, this message translates to:
  /// **'Next cycle around {time}'**
  String nextCycleAround(String time);

  /// No description provided for @emptyRecordsThisDay.
  ///
  /// In en, this message translates to:
  /// **'No records on this day'**
  String get emptyRecordsThisDay;

  /// No description provided for @selectDay.
  ///
  /// In en, this message translates to:
  /// **'Select day'**
  String get selectDay;

  /// No description provided for @babyProfile.
  ///
  /// In en, this message translates to:
  /// **'Baby profile'**
  String get babyProfile;

  /// No description provided for @babyName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get babyName;

  /// No description provided for @birthDate.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get birthDate;

  /// No description provided for @sex.
  ///
  /// In en, this message translates to:
  /// **'Sex'**
  String get sex;

  /// No description provided for @sexUnspecified.
  ///
  /// In en, this message translates to:
  /// **'Unspecified'**
  String get sexUnspecified;

  /// No description provided for @sexMale.
  ///
  /// In en, this message translates to:
  /// **'Boy'**
  String get sexMale;

  /// No description provided for @sexFemale.
  ///
  /// In en, this message translates to:
  /// **'Girl'**
  String get sexFemale;

  /// No description provided for @dueDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Due date (optional)'**
  String get dueDateOptional;

  /// No description provided for @gestationalWeeksOptional.
  ///
  /// In en, this message translates to:
  /// **'Gestational age at birth in weeks (optional)'**
  String get gestationalWeeksOptional;

  /// No description provided for @gestationalWeeksLabel.
  ///
  /// In en, this message translates to:
  /// **'Gestational weeks'**
  String get gestationalWeeksLabel;

  /// No description provided for @dueDateShort.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get dueDateShort;

  /// No description provided for @dueDateTapToSet.
  ///
  /// In en, this message translates to:
  /// **'Due  ·  tap to set'**
  String get dueDateTapToSet;

  /// No description provided for @setDueDate.
  ///
  /// In en, this message translates to:
  /// **'Set due date'**
  String get setDueDate;

  /// No description provided for @clearDueDate.
  ///
  /// In en, this message translates to:
  /// **'Clear due date'**
  String get clearDueDate;

  /// No description provided for @addBabyProfile.
  ///
  /// In en, this message translates to:
  /// **'Add baby profile'**
  String get addBabyProfile;

  /// No description provided for @addBaby.
  ///
  /// In en, this message translates to:
  /// **'Add baby'**
  String get addBaby;

  /// No description provided for @stockShared.
  ///
  /// In en, this message translates to:
  /// **'Shared family stock'**
  String get stockShared;

  /// No description provided for @editBabyProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit baby profile'**
  String get editBabyProfile;

  /// No description provided for @errorBirthDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the date of birth'**
  String get errorBirthDateRequired;

  /// No description provided for @errorBirthDateFuture.
  ///
  /// In en, this message translates to:
  /// **'Date of birth cannot be in the future'**
  String get errorBirthDateFuture;

  /// No description provided for @errorGestationalWeeks.
  ///
  /// In en, this message translates to:
  /// **'Enter gestational age between 22 and 44 weeks'**
  String get errorGestationalWeeks;

  /// No description provided for @ageLabel.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get ageLabel;

  /// No description provided for @correctedAgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Corrected age'**
  String get correctedAgeLabel;

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String daysCount(int count);

  /// No description provided for @weeksCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 week} other{{count} weeks}}'**
  String weeksCount(int count);

  /// No description provided for @monthsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String monthsCount(int count);

  /// No description provided for @ageJoined.
  ///
  /// In en, this message translates to:
  /// **'{first} and {second}'**
  String ageJoined(String first, String second);

  /// No description provided for @ageBeforeTerm.
  ///
  /// In en, this message translates to:
  /// **'Before term ({age})'**
  String ageBeforeTerm(String age);

  /// No description provided for @babyThisPattern.
  ///
  /// In en, this message translates to:
  /// **'This baby\'s pattern: {duration}'**
  String babyThisPattern(String duration);

  /// No description provided for @typicalForAge.
  ///
  /// In en, this message translates to:
  /// **'Typical range for this age: {duration}'**
  String typicalForAge(String duration);

  /// No description provided for @typicalDailySleep.
  ///
  /// In en, this message translates to:
  /// **'Typical daily sleep for this age: {duration}'**
  String typicalDailySleep(String duration);

  /// No description provided for @notMedicalAdvice.
  ///
  /// In en, this message translates to:
  /// **'Approximate values, not medical advice.'**
  String get notMedicalAdvice;

  /// No description provided for @growthNeedsBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Add the baby\'s date of birth to interpret growth by age.'**
  String get growthNeedsBirthDate;

  /// No description provided for @onboardingBabyHint.
  ///
  /// In en, this message translates to:
  /// **'Add your baby\'s date of birth to show age and improve feeding and sleep estimates.'**
  String get onboardingBabyHint;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @growth.
  ///
  /// In en, this message translates to:
  /// **'Growth'**
  String get growth;

  /// No description provided for @milestones.
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get milestones;

  /// No description provided for @vaccines.
  ///
  /// In en, this message translates to:
  /// **'Vaccines'**
  String get vaccines;

  /// No description provided for @appointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get appointments;

  /// No description provided for @vaccinesAndAppointments.
  ///
  /// In en, this message translates to:
  /// **'Vaccines and appointments'**
  String get vaccinesAndAppointments;

  /// No description provided for @height.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get height;

  /// No description provided for @centimetres.
  ///
  /// In en, this message translates to:
  /// **'{cm} cm'**
  String centimetres(String cm);

  /// No description provided for @addMilestone.
  ///
  /// In en, this message translates to:
  /// **'Add milestone'**
  String get addMilestone;

  /// No description provided for @addVaccine.
  ///
  /// In en, this message translates to:
  /// **'Add vaccine'**
  String get addVaccine;

  /// No description provided for @addAppointment.
  ///
  /// In en, this message translates to:
  /// **'Add appointment'**
  String get addAppointment;

  /// No description provided for @markGiven.
  ///
  /// In en, this message translates to:
  /// **'Mark as given'**
  String get markGiven;

  /// No description provided for @givenOn.
  ///
  /// In en, this message translates to:
  /// **'Given on {date}'**
  String givenOn(String date);

  /// No description provided for @scheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get scheduled;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @place.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get place;

  /// No description provided for @reminderOn.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminderOn;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderTime;

  /// No description provided for @reminderDailyHint.
  ///
  /// In en, this message translates to:
  /// **'Notification every day at this time'**
  String get reminderDailyHint;

  /// No description provided for @notificationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off. Enable them in system settings to get a daily reminder.'**
  String get notificationPermissionDenied;

  /// No description provided for @photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get takePhoto;

  /// No description provided for @pickPhoto.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get pickPhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @categoryMotor.
  ///
  /// In en, this message translates to:
  /// **'Motor'**
  String get categoryMotor;

  /// No description provided for @categorySocial.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get categorySocial;

  /// No description provided for @categoryLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get categoryLanguage;

  /// No description provided for @breakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get breakfast;

  /// No description provided for @lunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get lunch;

  /// No description provided for @dinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get dinner;

  /// No description provided for @snack.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get snack;

  /// No description provided for @kcalOptional.
  ///
  /// In en, this message translates to:
  /// **'kcal (optional)'**
  String get kcalOptional;

  /// No description provided for @dailyKcal.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal today'**
  String dailyKcal(int kcal);

  /// No description provided for @percentile.
  ///
  /// In en, this message translates to:
  /// **'Percentile'**
  String get percentile;

  /// No description provided for @defineBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Set the date of birth'**
  String get defineBirthDate;

  /// No description provided for @emptyMilestones.
  ///
  /// In en, this message translates to:
  /// **'No milestones yet.'**
  String get emptyMilestones;

  /// No description provided for @emptyCare.
  ///
  /// In en, this message translates to:
  /// **'No vaccines or appointments.'**
  String get emptyCare;

  /// No description provided for @emptyGrowth.
  ///
  /// In en, this message translates to:
  /// **'No growth measurements yet.'**
  String get emptyGrowth;

  /// No description provided for @emptyMother.
  ///
  /// In en, this message translates to:
  /// **'No meals, water, walks, or sleep logged today.'**
  String get emptyMother;

  /// No description provided for @latestMilestone.
  ///
  /// In en, this message translates to:
  /// **'Latest milestone'**
  String get latestMilestone;

  /// No description provided for @nextCare.
  ///
  /// In en, this message translates to:
  /// **'Next care'**
  String get nextCare;

  /// No description provided for @suggestedMilestoneSmile.
  ///
  /// In en, this message translates to:
  /// **'First smile'**
  String get suggestedMilestoneSmile;

  /// No description provided for @suggestedMilestoneSit.
  ///
  /// In en, this message translates to:
  /// **'Sat up'**
  String get suggestedMilestoneSit;

  /// No description provided for @suggestedMilestoneCrawl.
  ///
  /// In en, this message translates to:
  /// **'Crawled'**
  String get suggestedMilestoneCrawl;

  /// No description provided for @suggestedMilestoneWalk.
  ///
  /// In en, this message translates to:
  /// **'Walked'**
  String get suggestedMilestoneWalk;

  /// No description provided for @suggestedMilestoneWord.
  ///
  /// In en, this message translates to:
  /// **'First word'**
  String get suggestedMilestoneWord;

  /// No description provided for @errorHeight.
  ///
  /// In en, this message translates to:
  /// **'Enter a height greater than 0'**
  String get errorHeight;

  /// No description provided for @errorMeal.
  ///
  /// In en, this message translates to:
  /// **'Enter a description'**
  String get errorMeal;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter a title'**
  String get errorTitle;

  /// No description provided for @errorPhoto.
  ///
  /// In en, this message translates to:
  /// **'Could not save the photo'**
  String get errorPhoto;

  /// No description provided for @errorVaccineName.
  ///
  /// In en, this message translates to:
  /// **'Enter a vaccine name'**
  String get errorVaccineName;

  /// No description provided for @errorAppointmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter an appointment title'**
  String get errorAppointmentTitle;

  /// No description provided for @addMeal.
  ///
  /// In en, this message translates to:
  /// **'Add meal'**
  String get addMeal;

  /// No description provided for @heightCm.
  ///
  /// In en, this message translates to:
  /// **'Height (cm)'**
  String get heightCm;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @statTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {value}'**
  String statTotal(String value);

  /// No description provided for @sleepTimeRange.
  ///
  /// In en, this message translates to:
  /// **'{start}–{end}'**
  String sleepTimeRange(String start, String end);

  /// No description provided for @dayTotals.
  ///
  /// In en, this message translates to:
  /// **'Totals'**
  String get dayTotals;

  /// No description provided for @dayAverages.
  ///
  /// In en, this message translates to:
  /// **'Averages'**
  String get dayAverages;

  /// No description provided for @averageFeedingDuration.
  ///
  /// In en, this message translates to:
  /// **'Average feeding duration'**
  String get averageFeedingDuration;

  /// No description provided for @averageFeedingQuantity.
  ///
  /// In en, this message translates to:
  /// **'Average feeding amount'**
  String get averageFeedingQuantity;

  /// No description provided for @walk.
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get walk;

  /// No description provided for @startWalk.
  ///
  /// In en, this message translates to:
  /// **'Start walk'**
  String get startWalk;

  /// No description provided for @continueWalk.
  ///
  /// In en, this message translates to:
  /// **'Continue walk'**
  String get continueWalk;

  /// No description provided for @logWalk.
  ///
  /// In en, this message translates to:
  /// **'Log walk'**
  String get logWalk;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @distanceKm.
  ///
  /// In en, this message translates to:
  /// **'Distance (km)'**
  String get distanceKm;

  /// No description provided for @hintKm.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get hintKm;

  /// No description provided for @kilometers.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String kilometers(String km);

  /// No description provided for @walkSourceGps.
  ///
  /// In en, this message translates to:
  /// **'GPS'**
  String get walkSourceGps;

  /// No description provided for @walkSourceManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get walkSourceManual;

  /// No description provided for @trackingActive.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get trackingActive;

  /// No description provided for @trackingPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get trackingPaused;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location access is needed to measure the walk. You can allow it in Settings, or log the distance by hand.'**
  String get locationPermissionDenied;

  /// No description provided for @locationDisabled.
  ///
  /// In en, this message translates to:
  /// **'Turn on location services to measure the walk, or log the distance by hand.'**
  String get locationDisabled;

  /// No description provided for @enterManually.
  ///
  /// In en, this message translates to:
  /// **'Log by hand'**
  String get enterManually;

  /// No description provided for @confirmSaveWalk.
  ///
  /// In en, this message translates to:
  /// **'Save this walk?'**
  String get confirmSaveWalk;

  /// No description provided for @walkRecovered.
  ///
  /// In en, this message translates to:
  /// **'A previous walk was restored. Resume or finish it.'**
  String get walkRecovered;

  /// No description provided for @walkDraftLost.
  ///
  /// In en, this message translates to:
  /// **'The previous walk could not be restored.'**
  String get walkDraftLost;

  /// No description provided for @errorDistanceKm.
  ///
  /// In en, this message translates to:
  /// **'Enter a distance in km'**
  String get errorDistanceKm;

  /// No description provided for @todayWalkKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km walked today'**
  String todayWalkKm(String km);

  /// No description provided for @motherSleep.
  ///
  /// In en, this message translates to:
  /// **'Mother sleep'**
  String get motherSleep;

  /// No description provided for @sleepingNow.
  ///
  /// In en, this message translates to:
  /// **'Sleeping'**
  String get sleepingNow;

  /// No description provided for @woke.
  ///
  /// In en, this message translates to:
  /// **'Woke'**
  String get woke;

  /// No description provided for @wakeUp.
  ///
  /// In en, this message translates to:
  /// **'Wake up'**
  String get wakeUp;

  /// No description provided for @logMotherSleep.
  ///
  /// In en, this message translates to:
  /// **'Log sleep'**
  String get logMotherSleep;

  /// No description provided for @qualityBad.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get qualityBad;

  /// No description provided for @qualityOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get qualityOk;

  /// No description provided for @qualityGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get qualityGood;

  /// No description provided for @lastNightSleep.
  ///
  /// In en, this message translates to:
  /// **'Last night · {duration}'**
  String lastNightSleep(String duration);

  /// No description provided for @todayMotherSleep.
  ///
  /// In en, this message translates to:
  /// **'Today · {duration}'**
  String todayMotherSleep(String duration);

  /// No description provided for @typicalBedtime.
  ///
  /// In en, this message translates to:
  /// **'Usually falls asleep around {time}'**
  String typicalBedtime(String time);

  /// No description provided for @typicalBabyBedtime.
  ///
  /// In en, this message translates to:
  /// **'Typical bedtime ~{time}'**
  String typicalBabyBedtime(String time);

  /// No description provided for @averageMotherSleepDuration.
  ///
  /// In en, this message translates to:
  /// **'Average mother sleep duration'**
  String get averageMotherSleepDuration;

  /// No description provided for @motherSleepHoursChart.
  ///
  /// In en, this message translates to:
  /// **'Mother sleep hours'**
  String get motherSleepHoursChart;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Cerebro'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track feeding, sleep, and more. Sign in to share with family, or continue on this device only.'**
  String get welcomeSubtitle;

  /// No description provided for @continueLocal.
  ///
  /// In en, this message translates to:
  /// **'Continue without an account'**
  String get continueLocal;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @family.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get family;

  /// No description provided for @createFamily.
  ///
  /// In en, this message translates to:
  /// **'Create family'**
  String get createFamily;

  /// No description provided for @joinFamily.
  ///
  /// In en, this message translates to:
  /// **'Join family'**
  String get joinFamily;

  /// No description provided for @createFamilyShort.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get createFamilyShort;

  /// No description provided for @joinFamilyShort.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get joinFamilyShort;

  /// No description provided for @leaveFamily.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leaveFamily;

  /// No description provided for @useStock.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get useStock;

  /// No description provided for @inviteCode.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get inviteCode;

  /// No description provided for @copyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get copyCode;

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members;

  /// No description provided for @owner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get owner;

  /// No description provided for @removeMember.
  ///
  /// In en, this message translates to:
  /// **'Remove member'**
  String get removeMember;

  /// No description provided for @youLabel.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get youLabel;

  /// No description provided for @syncSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get syncSynced;

  /// No description provided for @syncSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get syncSyncing;

  /// No description provided for @syncOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline (local)'**
  String get syncOffline;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get displayName;

  /// No description provided for @errorAuth.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in. Check email and password.'**
  String get errorAuth;

  /// No description provided for @errorInvite.
  ///
  /// In en, this message translates to:
  /// **'Invalid invite code'**
  String get errorInvite;

  /// No description provided for @familyHint.
  ///
  /// In en, this message translates to:
  /// **'Create a family or join with an invite code to sync with other caregivers.'**
  String get familyHint;

  /// No description provided for @familyMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get familyMember;

  /// No description provided for @errorNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Supabase is not configured. Continue on this device only.'**
  String get errorNotConfigured;

  /// No description provided for @errorFamilySignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to create or join a family.'**
  String get errorFamilySignIn;

  /// No description provided for @errorFamilyCreateSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to create a family'**
  String get errorFamilyCreateSignIn;

  /// No description provided for @errorFamilyJoinSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to join a family'**
  String get errorFamilyJoinSignIn;

  /// No description provided for @familyNameHint.
  ///
  /// In en, this message translates to:
  /// **'Family name'**
  String get familyNameHint;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @errorFamilyPermission.
  ///
  /// In en, this message translates to:
  /// **'Only the owner can remove members.'**
  String get errorFamilyPermission;

  /// No description provided for @errorAlreadyInFamily.
  ///
  /// In en, this message translates to:
  /// **'Already in a family.'**
  String get errorAlreadyInFamily;

  /// No description provided for @errorFamilyUpdate.
  ///
  /// In en, this message translates to:
  /// **'Could not update the family.'**
  String get errorFamilyUpdate;

  /// No description provided for @errorSignOut.
  ///
  /// In en, this message translates to:
  /// **'Could not sign out.'**
  String get errorSignOut;

  /// No description provided for @codeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied.'**
  String get codeCopied;

  /// No description provided for @accountLocalHint.
  ///
  /// In en, this message translates to:
  /// **'Using this device only. Sign in to share with family.'**
  String get accountLocalHint;

  /// No description provided for @familyAskOwner.
  ///
  /// In en, this message translates to:
  /// **'Ask the family owner for the invite code.'**
  String get familyAskOwner;

  /// No description provided for @stock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stock;

  /// No description provided for @diapersStock.
  ///
  /// In en, this message translates to:
  /// **'Diapers'**
  String get diapersStock;

  /// No description provided for @wipesStock.
  ///
  /// In en, this message translates to:
  /// **'Wipes'**
  String get wipesStock;

  /// No description provided for @stockLow.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get stockLow;

  /// No description provided for @stockEmpty.
  ///
  /// In en, this message translates to:
  /// **'Stock is not set yet'**
  String get stockEmpty;

  /// No description provided for @setStock.
  ///
  /// In en, this message translates to:
  /// **'Set stock'**
  String get setStock;

  /// No description provided for @addPack.
  ///
  /// In en, this message translates to:
  /// **'+ Pack'**
  String get addPack;

  /// No description provided for @adjustStock.
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get adjustStock;

  /// No description provided for @deductFromStock.
  ///
  /// In en, this message translates to:
  /// **'Deduct from stock'**
  String get deductFromStock;

  /// No description provided for @usedWipes.
  ///
  /// In en, this message translates to:
  /// **'Wipes'**
  String get usedWipes;

  /// No description provided for @wipesStockAtZero.
  ///
  /// In en, this message translates to:
  /// **'Wipes stock is 0'**
  String get wipesStockAtZero;

  /// No description provided for @milkStock.
  ///
  /// In en, this message translates to:
  /// **'Formula'**
  String get milkStock;

  /// No description provided for @closedCans.
  ///
  /// In en, this message translates to:
  /// **'Closed cans'**
  String get closedCans;

  /// No description provided for @openCan.
  ///
  /// In en, this message translates to:
  /// **'Open can'**
  String get openCan;

  /// No description provided for @canWeight.
  ///
  /// In en, this message translates to:
  /// **'Can weight'**
  String get canWeight;

  /// No description provided for @scoop.
  ///
  /// In en, this message translates to:
  /// **'Scoop'**
  String get scoop;

  /// No description provided for @mlPerScoop.
  ///
  /// In en, this message translates to:
  /// **'ml per scoop'**
  String get mlPerScoop;

  /// No description provided for @approxPreparedMl.
  ///
  /// In en, this message translates to:
  /// **'≈ {ml} ml'**
  String approxPreparedMl(int ml);

  /// No description provided for @formulaStockAtZero.
  ///
  /// In en, this message translates to:
  /// **'Formula stock is 0'**
  String get formulaStockAtZero;

  /// No description provided for @milkStockCans.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 can} other{{count} cans}}'**
  String milkStockCans(int count);

  /// No description provided for @wipesPerChange.
  ///
  /// In en, this message translates to:
  /// **'Wipes per change'**
  String get wipesPerChange;

  /// No description provided for @packAmount.
  ///
  /// In en, this message translates to:
  /// **'Pack quantity'**
  String get packAmount;

  /// No description provided for @initialStock.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get initialStock;

  /// No description provided for @sleepCues.
  ///
  /// In en, this message translates to:
  /// **'Sleep cues'**
  String get sleepCues;

  /// No description provided for @sleepCuesShort.
  ///
  /// In en, this message translates to:
  /// **'Cues'**
  String get sleepCuesShort;

  /// No description provided for @sleepCueHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a cue, then what followed.'**
  String get sleepCueHint;

  /// No description provided for @cueYawn.
  ///
  /// In en, this message translates to:
  /// **'Yawn'**
  String get cueYawn;

  /// No description provided for @cueEyeRub.
  ///
  /// In en, this message translates to:
  /// **'Eyes'**
  String get cueEyeRub;

  /// No description provided for @cueStare.
  ///
  /// In en, this message translates to:
  /// **'Staring'**
  String get cueStare;

  /// No description provided for @cueFuss.
  ///
  /// In en, this message translates to:
  /// **'Fussing'**
  String get cueFuss;

  /// No description provided for @cueArch.
  ///
  /// In en, this message translates to:
  /// **'Arching'**
  String get cueArch;

  /// No description provided for @cueLateCry.
  ///
  /// In en, this message translates to:
  /// **'Late cry'**
  String get cueLateCry;

  /// No description provided for @followedByLabel.
  ///
  /// In en, this message translates to:
  /// **'Followed by'**
  String get followedByLabel;

  /// No description provided for @followedBySleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get followedBySleep;

  /// No description provided for @followedByFeeding.
  ///
  /// In en, this message translates to:
  /// **'Feeding'**
  String get followedByFeeding;

  /// No description provided for @followedByNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing'**
  String get followedByNothing;

  /// No description provided for @typicalCueVsSleep.
  ///
  /// In en, this message translates to:
  /// **'Typical cues: {cue} · Typical sleep start: {sleep}'**
  String typicalCueVsSleep(String cue, String sleep);

  /// No description provided for @errorSleepCueRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one cue'**
  String get errorSleepCueRequired;

  /// No description provided for @apagar.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get apagar;

  /// No description provided for @confirmApagarRecord.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get confirmApagarRecord;

  /// No description provided for @recordDeleted.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted'**
  String get recordDeleted;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({build})'**
  String appVersion(String version, String build);

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report · {date}'**
  String reportTitle(String date);

  /// No description provided for @todaySummary.
  ///
  /// In en, this message translates to:
  /// **'Today\'s summary'**
  String get todaySummary;

  /// No description provided for @shareReport.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareReport;

  /// No description provided for @reportEmptyDay.
  ///
  /// In en, this message translates to:
  /// **'No records on this day.'**
  String get reportEmptyDay;

  /// No description provided for @reportFeedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} feeds'**
  String reportFeedCount(int count);

  /// No description provided for @reportLastFeed.
  ///
  /// In en, this message translates to:
  /// **'Last at {time}'**
  String reportLastFeed(String time);

  /// No description provided for @reportAvgGap.
  ///
  /// In en, this message translates to:
  /// **'Average gap {duration}'**
  String reportAvgGap(String duration);

  /// No description provided for @reportBedtime.
  ///
  /// In en, this message translates to:
  /// **'Bedtime {time}'**
  String reportBedtime(String time);

  /// No description provided for @reportWake.
  ///
  /// In en, this message translates to:
  /// **'Wake {time}'**
  String reportWake(String time);

  /// No description provided for @reportWetCount.
  ///
  /// In en, this message translates to:
  /// **'{count} wet'**
  String reportWetCount(int count);

  /// No description provided for @reportDirtyCount.
  ///
  /// In en, this message translates to:
  /// **'{count} dirty'**
  String reportDirtyCount(int count);

  /// No description provided for @reportBothCount.
  ///
  /// In en, this message translates to:
  /// **'{count} both'**
  String reportBothCount(int count);

  /// No description provided for @reportWipesUsed.
  ///
  /// In en, this message translates to:
  /// **'{count} wipes'**
  String reportWipesUsed(int count);

  /// No description provided for @reportHealthCount.
  ///
  /// In en, this message translates to:
  /// **'{count}'**
  String reportHealthCount(int count);

  /// No description provided for @reportCuesCount.
  ///
  /// In en, this message translates to:
  /// **'{count}'**
  String reportCuesCount(int count);

  /// No description provided for @reportNotesCount.
  ///
  /// In en, this message translates to:
  /// **'{count}'**
  String reportNotesCount(int count);

  /// No description provided for @reportLessSleep.
  ///
  /// In en, this message translates to:
  /// **'Less sleep than yesterday ({delta})'**
  String reportLessSleep(String delta);

  /// No description provided for @reportMoreSleep.
  ///
  /// In en, this message translates to:
  /// **'More sleep than yesterday ({delta})'**
  String reportMoreSleep(String delta);

  /// No description provided for @reportMoreFeeds.
  ///
  /// In en, this message translates to:
  /// **'More feeds than yesterday'**
  String get reportMoreFeeds;

  /// No description provided for @reportFewerFeeds.
  ///
  /// In en, this message translates to:
  /// **'Fewer feeds than yesterday'**
  String get reportFewerFeeds;

  /// No description provided for @reportSimilarDay.
  ///
  /// In en, this message translates to:
  /// **'Similar day to yesterday'**
  String get reportSimilarDay;

  /// No description provided for @weeklyReport.
  ///
  /// In en, this message translates to:
  /// **'Weekly report'**
  String get weeklyReport;

  /// No description provided for @weeklyReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly report · {range}'**
  String weeklyReportTitle(String range);

  /// No description provided for @weeklyReportEmpty.
  ///
  /// In en, this message translates to:
  /// **'No data for this week yet'**
  String get weeklyReportEmpty;

  /// No description provided for @weeklyNoWeigh.
  ///
  /// In en, this message translates to:
  /// **'No weigh-in this week'**
  String get weeklyNoWeigh;

  /// No description provided for @weeklyAvgPerDay.
  ///
  /// In en, this message translates to:
  /// **'Average {value} per day'**
  String weeklyAvgPerDay(String value);

  /// No description provided for @weeklyWeightDelta.
  ///
  /// In en, this message translates to:
  /// **'{delta} vs previous week'**
  String weeklyWeightDelta(String delta);

  /// No description provided for @weeklyShortSleep.
  ///
  /// In en, this message translates to:
  /// **'Shorter sleep {when}.'**
  String weeklyShortSleep(String when);

  /// No description provided for @weeklyMostFeeds.
  ///
  /// In en, this message translates to:
  /// **'{count} feeds {when}.'**
  String weeklyMostFeeds(int count, String when);

  /// No description provided for @weeklySummaryFallback.
  ///
  /// In en, this message translates to:
  /// **'{feeds} feeds. {sleep} of sleep.'**
  String weeklySummaryFallback(int feeds, String sleep);

  /// No description provided for @weeklyWhenMon.
  ///
  /// In en, this message translates to:
  /// **'on Monday'**
  String get weeklyWhenMon;

  /// No description provided for @weeklyWhenTue.
  ///
  /// In en, this message translates to:
  /// **'on Tuesday'**
  String get weeklyWhenTue;

  /// No description provided for @weeklyWhenWed.
  ///
  /// In en, this message translates to:
  /// **'on Wednesday'**
  String get weeklyWhenWed;

  /// No description provided for @weeklyWhenThu.
  ///
  /// In en, this message translates to:
  /// **'on Thursday'**
  String get weeklyWhenThu;

  /// No description provided for @weeklyWhenFri.
  ///
  /// In en, this message translates to:
  /// **'on Friday'**
  String get weeklyWhenFri;

  /// No description provided for @weeklyWhenSat.
  ///
  /// In en, this message translates to:
  /// **'on Saturday'**
  String get weeklyWhenSat;

  /// No description provided for @weeklyWhenSun.
  ///
  /// In en, this message translates to:
  /// **'on Sunday'**
  String get weeklyWhenSun;

  /// No description provided for @weeklyReportNotification.
  ///
  /// In en, this message translates to:
  /// **'Weekly report'**
  String get weeklyReportNotification;

  /// No description provided for @historyFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get historyFilterAll;

  /// No description provided for @historyFilterEmpty.
  ///
  /// In en, this message translates to:
  /// **'No records of this type on this day'**
  String get historyFilterEmpty;

  /// No description provided for @sleepOverlapImpossible.
  ///
  /// In en, this message translates to:
  /// **'Not possible. There is already a sleep from {start} to {end}.'**
  String sleepOverlapImpossible(String start, String end);

  /// No description provided for @sleepOverlapEditSleep.
  ///
  /// In en, this message translates to:
  /// **'Edit the sleep'**
  String get sleepOverlapEditSleep;

  /// No description provided for @insideSleep.
  ///
  /// In en, this message translates to:
  /// **'During sleep'**
  String get insideSleep;

  /// No description provided for @solids.
  ///
  /// In en, this message translates to:
  /// **'Solids'**
  String get solids;

  /// No description provided for @solidFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get solidFood;

  /// No description provided for @solidGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get solidGroup;

  /// No description provided for @solidTexture.
  ///
  /// In en, this message translates to:
  /// **'Texture'**
  String get solidTexture;

  /// No description provided for @solidReaction.
  ///
  /// In en, this message translates to:
  /// **'Reaction'**
  String get solidReaction;

  /// No description provided for @solidGroupVegetables.
  ///
  /// In en, this message translates to:
  /// **'Vegetables'**
  String get solidGroupVegetables;

  /// No description provided for @solidGroupFruit.
  ///
  /// In en, this message translates to:
  /// **'Fruit'**
  String get solidGroupFruit;

  /// No description provided for @solidGroupCereal.
  ///
  /// In en, this message translates to:
  /// **'Cereals'**
  String get solidGroupCereal;

  /// No description provided for @solidGroupProtein.
  ///
  /// In en, this message translates to:
  /// **'Meat/Fish/Egg'**
  String get solidGroupProtein;

  /// No description provided for @solidGroupYogurt.
  ///
  /// In en, this message translates to:
  /// **'Yogurt'**
  String get solidGroupYogurt;

  /// No description provided for @solidGroupOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get solidGroupOther;

  /// No description provided for @solidTexturePuree.
  ///
  /// In en, this message translates to:
  /// **'Purée'**
  String get solidTexturePuree;

  /// No description provided for @solidTextureThicker.
  ///
  /// In en, this message translates to:
  /// **'Thicker'**
  String get solidTextureThicker;

  /// No description provided for @solidTexturePieces.
  ///
  /// In en, this message translates to:
  /// **'Pieces'**
  String get solidTexturePieces;

  /// No description provided for @solidAmount.
  ///
  /// In en, this message translates to:
  /// **'Approximate amount'**
  String get solidAmount;

  /// No description provided for @solidUnitSpoons.
  ///
  /// In en, this message translates to:
  /// **'Spoons'**
  String get solidUnitSpoons;

  /// No description provided for @solidReactionAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get solidReactionAccepted;

  /// No description provided for @solidReactionRefused.
  ///
  /// In en, this message translates to:
  /// **'Refused'**
  String get solidReactionRefused;

  /// No description provided for @solidReactionReaction.
  ///
  /// In en, this message translates to:
  /// **'Reaction'**
  String get solidReactionReaction;

  /// No description provided for @solidTipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get solidTipsTitle;

  /// No description provided for @solidTipStartAge.
  ///
  /// In en, this message translates to:
  /// **'Start at 6 months, never before 4'**
  String get solidTipStartAge;

  /// No description provided for @solidTipNewGroup.
  ///
  /// In en, this message translates to:
  /// **'Wait 2–3 days between new groups'**
  String get solidTipNewGroup;

  /// No description provided for @solidTipHoney.
  ///
  /// In en, this message translates to:
  /// **'Avoid honey before 12 months'**
  String get solidTipHoney;

  /// No description provided for @solidTipAllergens.
  ///
  /// In en, this message translates to:
  /// **'Do not delay allergens (egg, fish, gluten) past 7 months'**
  String get solidTipAllergens;

  /// No description provided for @solidDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Approximate values, not medical advice.'**
  String get solidDisclaimer;

  /// No description provided for @errorSolidFood.
  ///
  /// In en, this message translates to:
  /// **'Enter the food'**
  String get errorSolidFood;

  /// No description provided for @errorSolidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than 0'**
  String get errorSolidAmount;

  /// No description provided for @creche.
  ///
  /// In en, this message translates to:
  /// **'Daycare'**
  String get creche;

  /// No description provided for @crecheIntake.
  ///
  /// In en, this message translates to:
  /// **'Drop-off note'**
  String get crecheIntake;

  /// No description provided for @crecheLastFeed.
  ///
  /// In en, this message translates to:
  /// **'Last feed'**
  String get crecheLastFeed;

  /// No description provided for @crecheNightSleepHint.
  ///
  /// In en, this message translates to:
  /// **'Hours or woke at'**
  String get crecheNightSleepHint;

  /// No description provided for @crecheMedsAllergies.
  ///
  /// In en, this message translates to:
  /// **'Medicines / allergies'**
  String get crecheMedsAllergies;

  /// No description provided for @crecheDayNotesHint.
  ///
  /// In en, this message translates to:
  /// **'has an appointment at 3pm'**
  String get crecheDayNotesHint;

  /// No description provided for @crecheLog.
  ///
  /// In en, this message translates to:
  /// **'Daycare log'**
  String get crecheLog;

  /// No description provided for @crecheLeft.
  ///
  /// In en, this message translates to:
  /// **'What I leave'**
  String get crecheLeft;

  /// No description provided for @crecheDiapers.
  ///
  /// In en, this message translates to:
  /// **'Diapers at daycare'**
  String get crecheDiapers;

  /// No description provided for @crecheWipes.
  ///
  /// In en, this message translates to:
  /// **'Wipes at daycare'**
  String get crecheWipes;

  /// No description provided for @crecheMilk.
  ///
  /// In en, this message translates to:
  /// **'Milk'**
  String get crecheMilk;

  /// No description provided for @crecheBroughtToday.
  ///
  /// In en, this message translates to:
  /// **'Brought today'**
  String get crecheBroughtToday;

  /// No description provided for @crecheStockEmpty.
  ///
  /// In en, this message translates to:
  /// **'Daycare stock at 0 — bring more'**
  String get crecheStockEmpty;

  /// No description provided for @crecheDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Shared records, not a substitute for talking to the daycare.'**
  String get crecheDisclaimer;

  /// No description provided for @crecheMood.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get crecheMood;

  /// No description provided for @crecheMoodWell.
  ///
  /// In en, this message translates to:
  /// **'Well'**
  String get crecheMoodWell;

  /// No description provided for @crecheMoodIrritable.
  ///
  /// In en, this message translates to:
  /// **'Fussy'**
  String get crecheMoodIrritable;

  /// No description provided for @crecheMoodSleepy.
  ///
  /// In en, this message translates to:
  /// **'Sleepy'**
  String get crecheMoodSleepy;

  /// No description provided for @crecheActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get crecheActivity;

  /// No description provided for @crecheHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get crecheHome;

  /// No description provided for @crecheSharedFamily.
  ///
  /// In en, this message translates to:
  /// **'Shared with the family'**
  String get crecheSharedFamily;

  /// No description provided for @crecheInviteCaregiver.
  ///
  /// In en, this message translates to:
  /// **'Invite a caregiver in the family'**
  String get crecheInviteCaregiver;

  /// No description provided for @crecheCans.
  ///
  /// In en, this message translates to:
  /// **'Cans'**
  String get crecheCans;

  /// No description provided for @crecheGrams.
  ///
  /// In en, this message translates to:
  /// **'Grams'**
  String get crecheGrams;

  /// No description provided for @crecheHomeLine.
  ///
  /// In en, this message translates to:
  /// **'Daycare: {diapers} diapers · {wipes} wipes'**
  String crecheHomeLine(int diapers, int wipes);

  /// No description provided for @crecheSummary.
  ///
  /// In en, this message translates to:
  /// **'Home {home} · Daycare {creche}'**
  String crecheSummary(int home, int creche);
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
