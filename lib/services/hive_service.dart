import 'package:hive_flutter/hive_flutter.dart';

import '../models/diaper.dart';
import '../models/feeding.dart';
import '../models/medication.dart';
import '../models/note.dart';
import '../models/sleep_session.dart';
import '../models/symptom.dart';
import '../models/water_entry.dart';
import '../models/weight_entry.dart';

class HiveService {
  static const feedingsBox = 'feedings';
  static const sleepsBox = 'sleeps';
  static const diapersBox = 'diapers';
  static const weightsBox = 'weights';
  static const watersBox = 'waters';
  static const notesBox = 'notes';
  static const settingsBox = 'settings';
  static const symptomsBox = 'symptoms';
  static const medicationsBox = 'medications';

  static const themeModeKey = 'themeMode';
  static const nightModeKey = 'nightMode';
  static const localeKey = 'locale';
  static const feedingReminderEnabledKey = 'feedingReminderEnabled';
  static const feedingReminderHoursKey = 'feedingReminderHours';
  static const weighReminderEnabledKey = 'weighReminderEnabled';
  static const weighReminderDaysKey = 'weighReminderDays';
  static const notificationsEnabledKey = 'notificationsEnabled';
  static const quietHoursStartKey = 'quietHoursStart';
  static const quietHoursEndKey = 'quietHoursEnd';
  static const reminderSnoozeUntilKey = 'reminderSnoozeUntil';
  static const dismissedFeedingIdKey = 'dismissedFeedingId';
  static const dismissedWeightIdKey = 'dismissedWeightId';
  static const dismissedFeedingAtMillisKey = 'dismissedFeedingAtMillis';
  static const dismissedWeightDateMillisKey = 'dismissedWeightDateMillis';
  static const dismissedMedicationIdKey = 'dismissedMedicationId';
  static const dismissedMedicationAtMillisKey = 'dismissedMedicationAtMillis';

  static const boxNames = [
    feedingsBox,
    sleepsBox,
    diapersBox,
    weightsBox,
    watersBox,
    notesBox,
    settingsBox,
    symptomsBox,
    medicationsBox,
  ];

  static Future<void> init() async {
    await Hive.initFlutter();
    _registerAdapters();
    await _openBoxes();
  }

  static Future<void> initForTest(String path) async {
    await Hive.close();
    Hive.init(path);
    _registerAdapters();
    for (final name in boxNames) {
      await Hive.deleteBoxFromDisk(name);
    }
    await _openBoxes();
  }

  static void _registerAdapters() {
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(FeedingAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(SleepSessionAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(DiaperAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(WeightEntryAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(WaterEntryAdapter());
    }
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(NoteAdapter());
    }
    if (!Hive.isAdapterRegistered(6)) {
      Hive.registerAdapter(SymptomAdapter());
    }
    if (!Hive.isAdapterRegistered(7)) {
      Hive.registerAdapter(MedicationAdapter());
    }
  }

  static Future<void> _openBoxes() async {
    await Future.wait([
      Hive.openBox<Feeding>(feedingsBox),
      Hive.openBox<SleepSession>(sleepsBox),
      Hive.openBox<Diaper>(diapersBox),
      Hive.openBox<WeightEntry>(weightsBox),
      Hive.openBox<WaterEntry>(watersBox),
      Hive.openBox<Note>(notesBox),
      Hive.openBox(settingsBox),
      Hive.openBox<Symptom>(symptomsBox),
      Hive.openBox<Medication>(medicationsBox),
    ]);
  }
}
