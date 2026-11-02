import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import '../services/hive_boxes.dart';

final feedingBoxProvider = Provider<Box<Feeding>>((ref) => HiveBoxes.feedings);

final sleepBoxProvider =
    Provider<Box<SleepSession>>((ref) => HiveBoxes.sleeps);

final diaperBoxProvider = Provider<Box<Diaper>>((ref) => HiveBoxes.diapers);

final weightBoxProvider =
    Provider<Box<WeightEntry>>((ref) => HiveBoxes.weights);

final waterBoxProvider = Provider<Box<WaterEntry>>((ref) => HiveBoxes.waters);

final noteBoxProvider = Provider<Box<Note>>((ref) => HiveBoxes.notes);

final settingsBoxProvider = Provider<Box<dynamic>>((ref) => HiveBoxes.settings);

final symptomBoxProvider = Provider<Box<Symptom>>((ref) => HiveBoxes.symptoms);

final medicationBoxProvider =
    Provider<Box<Medication>>((ref) => HiveBoxes.medications);

final babyProfileBoxProvider =
    Provider<Box<BabyProfile>>((ref) => HiveBoxes.babyProfiles);

final milestoneBoxProvider =
    Provider<Box<Milestone>>((ref) => HiveBoxes.milestones);

final vaccineBoxProvider =
    Provider<Box<Vaccine>>((ref) => HiveBoxes.vaccines);

final appointmentBoxProvider =
    Provider<Box<Appointment>>((ref) => HiveBoxes.appointments);

final heightBoxProvider =
    Provider<Box<HeightEntry>>((ref) => HiveBoxes.heights);

final motherMealBoxProvider =
    Provider<Box<MotherMeal>>((ref) => HiveBoxes.motherMeals);

final motherWaterBoxProvider =
    Provider<Box<MotherWater>>((ref) => HiveBoxes.motherWaters);

final motherWalkBoxProvider =
    Provider<Box<MotherWalk>>((ref) => HiveBoxes.motherWalks);

final motherSleepBoxProvider =
    Provider<Box<MotherSleep>>((ref) => HiveBoxes.motherSleeps);

final recordSyncBoxProvider =
    Provider<Box<SyncMeta>>((ref) => HiveBoxes.recordSync);

final familiesBoxProvider =
    Provider<Box<FamilyCache>>((ref) => HiveBoxes.families);

final inventoryBoxProvider =
    Provider<Box<InventoryItem>>((ref) => HiveBoxes.inventory);

final formulaStockBoxProvider =
    Provider<Box<FormulaStock>>((ref) => HiveBoxes.formulaStock);

final sleepCueBoxProvider =
    Provider<Box<SleepCue>>((ref) => HiveBoxes.sleepCues);

final solidFoodBoxProvider =
    Provider<Box<SolidFood>>((ref) => HiveBoxes.solidFoods);

final careOriginBoxProvider =
    Provider<Box<CareOrigin>>((ref) => HiveBoxes.careOrigins);

final crecheIntakeBoxProvider =
    Provider<Box<CrecheIntake>>((ref) => HiveBoxes.crecheIntakes);

final crecheStockBoxProvider =
    Provider<Box<CrecheStock>>((ref) => HiveBoxes.crecheStock);
