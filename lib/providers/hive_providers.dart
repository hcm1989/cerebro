import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../models/diaper.dart';
import '../models/feeding.dart';
import '../models/medication.dart';
import '../models/note.dart';
import '../models/sleep_session.dart';
import '../models/symptom.dart';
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
