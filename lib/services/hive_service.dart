import 'package:hive_flutter/hive_flutter.dart';

import '../models/appointment.dart';
import '../models/baby_profile.dart';
import '../models/care_origin.dart';
import '../models/creche_intake.dart';
import '../models/creche_stock.dart';
import '../models/diaper.dart';
import '../models/family.dart';
import '../models/feeding.dart';
import '../models/formula_stock.dart';
import '../models/height_entry.dart';
import '../models/inventory_item.dart';
import '../models/medication.dart';
import '../models/milestone.dart';
import '../models/mother_meal.dart';
import '../models/mother_sleep.dart';
import '../models/mother_walk.dart';
import '../models/mother_water.dart';
import '../models/note.dart';
import '../models/sleep_cue.dart';
import '../models/solid_food.dart';
import '../models/sleep_session.dart';
import '../models/symptom.dart';
import '../models/sync_meta.dart';
import '../models/vaccine.dart';
import '../models/water_entry.dart';
import '../models/weight_entry.dart';
import 'baby_migration.dart';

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
  static const babyProfilesBox = 'baby_profiles';
  static const milestonesBox = 'milestones';
  static const vaccinesBox = 'vaccines';
  static const appointmentsBox = 'appointments';
  static const heightsBox = 'heights';
  static const motherMealsBox = 'mother_meals';
  static const motherWatersBox = 'mother_waters';
  static const motherWalksBox = 'mother_walks';
  static const motherSleepsBox = 'mother_sleeps';
  static const recordSyncBox = 'record_sync';
  static const familiesBox = 'families';
  static const inventoryBox = 'inventory';
  static const formulaStockBox = 'formula_stock';
  static const sleepCuesBox = 'sleep_cues';
  static const solidFoodsBox = 'solid_foods';
  static const careOriginsBox = 'care_origins';
  static const crecheIntakesBox = 'creche_intakes';
  static const crecheStockBox = 'creche_stock';
  static const currentBabyProfileKey = 'current';
  static const currentFamilyKey = 'current';
  static const walkDraftKey = 'walkDraft';
  static const familyIdKey = 'familyId';
  static const inviteCodeKey = 'inviteCode';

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
  static const quietHoursModeKey = 'quietHoursMode';
  static const quietHoursStartMinutesKey = 'quietHoursStartMinutes';
  static const quietHoursEndMinutesKey = 'quietHoursEndMinutes';
  static const learnedNightStartMinutesKey = 'learnedNightStartMinutes';
  static const learnedNightEndMinutesKey = 'learnedNightEndMinutes';
  static const suppressNightFeedingRemindersKey =
      'suppressNightFeedingReminders';
  static const reminderSnoozeUntilKey = 'reminderSnoozeUntil';
  static const dismissedFeedingIdKey = 'dismissedFeedingId';
  static const dismissedWeightIdKey = 'dismissedWeightId';
  static const dismissedFeedingAtMillisKey = 'dismissedFeedingAtMillis';
  static const dismissedWeightDateMillisKey = 'dismissedWeightDateMillis';
  static const dismissedMedicationIdKey = 'dismissedMedicationId';
  static const dismissedMedicationAtMillisKey = 'dismissedMedicationAtMillis';
  static const monthiversaryEnabledKey = 'monthiversaryEnabled';
  static const birthdayReminderEnabledKey = 'birthdayReminderEnabled';
  static const dismissedAnniversaryBabyIdKey = 'dismissedAnniversaryBabyId';
  static const dismissedAnniversaryDateMillisKey =
      'dismissedAnniversaryDateMillis';
  static const wipesDefaultWetKey = 'wipesDefaultWet';
  static const wipesDefaultDirtyKey = 'wipesDefaultDirty';
  static const wipesDefaultBothKey = 'wipesDefaultBoth';
  static const activeBabyIdKey = 'activeBabyId';
  static const stockSharedKey = 'stockShared';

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
    babyProfilesBox,
    milestonesBox,
    vaccinesBox,
    appointmentsBox,
    heightsBox,
    motherMealsBox,
    motherWatersBox,
    motherWalksBox,
    motherSleepsBox,
    recordSyncBox,
    familiesBox,
    inventoryBox,
    formulaStockBox,
    sleepCuesBox,
    solidFoodsBox,
    careOriginsBox,
    crecheIntakesBox,
    crecheStockBox,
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
    if (!Hive.isAdapterRegistered(8)) {
      Hive.registerAdapter(BabyProfileAdapter());
    }
    if (!Hive.isAdapterRegistered(9)) {
      Hive.registerAdapter(MilestoneAdapter());
    }
    if (!Hive.isAdapterRegistered(10)) {
      Hive.registerAdapter(VaccineAdapter());
    }
    if (!Hive.isAdapterRegistered(11)) {
      Hive.registerAdapter(AppointmentAdapter());
    }
    if (!Hive.isAdapterRegistered(12)) {
      Hive.registerAdapter(HeightEntryAdapter());
    }
    if (!Hive.isAdapterRegistered(13)) {
      Hive.registerAdapter(MotherMealAdapter());
    }
    if (!Hive.isAdapterRegistered(14)) {
      Hive.registerAdapter(MotherWaterAdapter());
    }
    if (!Hive.isAdapterRegistered(15)) {
      Hive.registerAdapter(MotherWalkAdapter());
    }
    if (!Hive.isAdapterRegistered(16)) {
      Hive.registerAdapter(MotherSleepAdapter());
    }
    if (!Hive.isAdapterRegistered(17)) {
      Hive.registerAdapter(SyncMetaAdapter());
    }
    if (!Hive.isAdapterRegistered(18)) {
      Hive.registerAdapter(FamilyCacheAdapter());
    }
    if (!Hive.isAdapterRegistered(19)) {
      Hive.registerAdapter(InventoryItemAdapter());
    }
    if (!Hive.isAdapterRegistered(20)) {
      Hive.registerAdapter(SleepCueAdapter());
    }
    if (!Hive.isAdapterRegistered(21)) {
      Hive.registerAdapter(FormulaStockAdapter());
    }
    if (!Hive.isAdapterRegistered(22)) {
      Hive.registerAdapter(SolidFoodAdapter());
    }
    if (!Hive.isAdapterRegistered(23)) {
      Hive.registerAdapter(CareOriginAdapter());
    }
    if (!Hive.isAdapterRegistered(24)) {
      Hive.registerAdapter(CrecheIntakeAdapter());
    }
    if (!Hive.isAdapterRegistered(25)) {
      Hive.registerAdapter(CrecheStockAdapter());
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
      Hive.openBox<BabyProfile>(babyProfilesBox),
      Hive.openBox<Milestone>(milestonesBox),
      Hive.openBox<Vaccine>(vaccinesBox),
      Hive.openBox<Appointment>(appointmentsBox),
      Hive.openBox<HeightEntry>(heightsBox),
      Hive.openBox<MotherMeal>(motherMealsBox),
      Hive.openBox<MotherWater>(motherWatersBox),
      Hive.openBox<MotherWalk>(motherWalksBox),
      Hive.openBox<MotherSleep>(motherSleepsBox),
      Hive.openBox<SyncMeta>(recordSyncBox),
      Hive.openBox<FamilyCache>(familiesBox),
      Hive.openBox<InventoryItem>(inventoryBox),
      Hive.openBox<FormulaStock>(formulaStockBox),
      Hive.openBox<SleepCue>(sleepCuesBox),
      Hive.openBox<SolidFood>(solidFoodsBox),
      Hive.openBox<CareOrigin>(careOriginsBox),
      Hive.openBox<CrecheIntake>(crecheIntakesBox),
      Hive.openBox<CrecheStock>(crecheStockBox),
    ]);
    migrateExistingRowsToActiveBaby();
  }
}
