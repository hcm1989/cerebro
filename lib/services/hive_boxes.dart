import 'package:hive/hive.dart';

import '../models/diaper.dart';
import '../models/feeding.dart';
import '../models/medication.dart';
import '../models/note.dart';
import '../models/sleep_session.dart';
import '../models/symptom.dart';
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
}
