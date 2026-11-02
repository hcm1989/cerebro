import 'package:hive/hive.dart';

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
import 'hive_service.dart';

class HiveBoxes {
  static Box<Feeding> get feedings =>
      Hive.box<Feeding>(HiveService.feedingsBox);

  static Box<SleepSession> get sleeps =>
      Hive.box<SleepSession>(HiveService.sleepsBox);

  static Box<Diaper> get diapers => Hive.box<Diaper>(HiveService.diapersBox);

  static Box<WeightEntry> get weights =>
      Hive.box<WeightEntry>(HiveService.weightsBox);

  static Box<WaterEntry> get waters =>
      Hive.box<WaterEntry>(HiveService.watersBox);

  static Box<Note> get notes => Hive.box<Note>(HiveService.notesBox);

  static Box<dynamic> get settings => Hive.box(HiveService.settingsBox);

  static Box<Symptom> get symptoms =>
      Hive.box<Symptom>(HiveService.symptomsBox);

  static Box<Medication> get medications =>
      Hive.box<Medication>(HiveService.medicationsBox);

  static Box<BabyProfile> get babyProfiles =>
      Hive.box<BabyProfile>(HiveService.babyProfilesBox);

  static Box<Milestone> get milestones =>
      Hive.box<Milestone>(HiveService.milestonesBox);

  static Box<Vaccine> get vaccines =>
      Hive.box<Vaccine>(HiveService.vaccinesBox);

  static Box<Appointment> get appointments =>
      Hive.box<Appointment>(HiveService.appointmentsBox);

  static Box<HeightEntry> get heights =>
      Hive.box<HeightEntry>(HiveService.heightsBox);

  static Box<MotherMeal> get motherMeals =>
      Hive.box<MotherMeal>(HiveService.motherMealsBox);

  static Box<MotherWater> get motherWaters =>
      Hive.box<MotherWater>(HiveService.motherWatersBox);

  static Box<MotherWalk> get motherWalks =>
      Hive.box<MotherWalk>(HiveService.motherWalksBox);

  static Box<MotherSleep> get motherSleeps =>
      Hive.box<MotherSleep>(HiveService.motherSleepsBox);

  static Box<SyncMeta> get recordSync =>
      Hive.box<SyncMeta>(HiveService.recordSyncBox);

  static Box<FamilyCache> get families =>
      Hive.box<FamilyCache>(HiveService.familiesBox);

  static Box<InventoryItem> get inventory =>
      Hive.box<InventoryItem>(HiveService.inventoryBox);

  static Box<FormulaStock> get formulaStock =>
      Hive.box<FormulaStock>(HiveService.formulaStockBox);

  static Box<SleepCue> get sleepCues =>
      Hive.box<SleepCue>(HiveService.sleepCuesBox);

  static Box<SolidFood> get solidFoods =>
      Hive.box<SolidFood>(HiveService.solidFoodsBox);

  static Box<CareOrigin> get careOrigins =>
      Hive.box<CareOrigin>(HiveService.careOriginsBox);

  static Box<CrecheIntake> get crecheIntakes =>
      Hive.box<CrecheIntake>(HiveService.crecheIntakesBox);

  static Box<CrecheStock> get crecheStock =>
      Hive.box<CrecheStock>(HiveService.crecheStockBox);
}
