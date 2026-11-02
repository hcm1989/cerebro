import '../models/appointment.dart';
import '../models/baby_profile.dart';
import '../models/care_origin.dart';
import '../models/creche_intake.dart';
import '../models/creche_stock.dart';
import '../models/diaper.dart';
import '../models/feeding.dart';
import '../models/height_entry.dart';
import '../models/medication.dart';
import '../models/milestone.dart';
import '../models/mother_meal.dart';
import '../models/mother_sleep.dart';
import '../models/mother_walk.dart';
import '../models/mother_water.dart';
import '../models/note.dart';
import '../models/sleep_session.dart';
import '../models/solid_food.dart';
import '../models/symptom.dart';
import '../models/sync_meta.dart';
import '../models/vaccine.dart';
import '../models/water_entry.dart';
import '../models/weight_entry.dart';

/// Names stored in `records.collection`.
class SyncCollections {
  static const feeding = 'feeding';
  static const sleep = 'sleep';
  static const diaper = 'diaper';
  static const weight = 'weight';
  static const height = 'height';
  static const water = 'water';
  static const notes = 'notes';
  static const symptom = 'symptom';
  static const medication = 'medication';
  static const milestone = 'milestone';
  static const vaccine = 'vaccine';
  static const appointment = 'appointment';
  static const motherMeal = 'mother_meal';
  static const motherWater = 'mother_water';
  static const motherWalk = 'mother_walk';
  static const motherSleep = 'mother_sleep';
  static const babyProfile = 'baby_profile';
  static const solidFood = 'solid_food';
  static const careOrigin = 'care_origin';
  static const crecheIntake = 'creche_intake';
  static const crecheStock = 'creche_stock';

  static const all = <String>[
    feeding,
    sleep,
    diaper,
    weight,
    height,
    water,
    notes,
    symptom,
    medication,
    milestone,
    vaccine,
    appointment,
    motherMeal,
    motherWater,
    motherWalk,
    motherSleep,
    babyProfile,
    solidFood,
    careOrigin,
    crecheIntake,
    crecheStock,
  ];
}

/// Last write wins when [remoteUpdatedAt] is strictly after [localUpdatedAt].
bool applyRemoteIfNewer(DateTime? localUpdatedAt, DateTime remoteUpdatedAt) {
  if (localUpdatedAt == null) return true;
  return remoteUpdatedAt.toUtc().isAfter(localUpdatedAt.toUtc());
}

class RemoteDocument {
  const RemoteDocument({
    required this.collection,
    required this.recordId,
    required this.updatedAt,
    required this.createdBy,
    required this.createdByName,
    required this.deleted,
    required this.payload,
  });

  final String collection;
  final String recordId;
  final DateTime updatedAt;
  final String createdBy;
  final String createdByName;
  final bool deleted;
  final Map<String, dynamic> payload;

  Map<String, dynamic> toJson() {
    return {
      'collection': collection,
      'record_id': recordId,
      'updated_at': updatedAt.toIso8601String(),
      'created_by': createdBy,
      'created_by_name': createdByName,
      'deleted': deleted,
      'payload': payload,
    };
  }

  factory RemoteDocument.fromJson(dynamic raw) {
    final json = _asJsonMap(raw);
    return RemoteDocument(
      collection: _string(json['collection']),
      recordId: _string(json['record_id']),
      updatedAt: _dateTime(json['updated_at']),
      createdBy: _stringOrEmpty(json['created_by']),
      createdByName: _stringOrEmpty(json['created_by_name']),
      deleted: _bool(json['deleted']),
      payload: _asJsonMap(json['payload'] ?? const <String, dynamic>{}),
    );
  }

  factory RemoteDocument.fromSyncMeta(
    SyncMeta meta,
    Map<String, dynamic> payload,
  ) {
    return RemoteDocument(
      collection: meta.collection,
      recordId: meta.id,
      updatedAt: meta.updatedAt,
      createdBy: meta.createdById,
      createdByName: meta.createdByName,
      deleted: meta.deleted,
      payload: payload,
    );
  }

  String get documentKey => RemoteMappers.documentKey(collection, recordId);
}

class RemoteMappers {
  static String documentKey(String collection, String recordId) {
    return '$collection|$recordId';
  }

  static Map<String, dynamic> toRemoteDocument({
    required String collection,
    required String recordId,
    required DateTime updatedAt,
    required String createdBy,
    required String createdByName,
    required bool deleted,
    required Map<String, dynamic> payload,
  }) {
    return RemoteDocument(
      collection: collection,
      recordId: recordId,
      updatedAt: updatedAt,
      createdBy: createdBy,
      createdByName: createdByName,
      deleted: deleted,
      payload: payload,
    ).toJson();
  }

  /// Upserts by `collection`+`record_id`. Newer `updated_at` wins.
  static void upsertDocument(
    Map<String, Map<String, dynamic>> byKey,
    Map<String, dynamic> document,
  ) {
    final parsed = RemoteDocument.fromJson(document);
    final key = parsed.documentKey;
    final existing = byKey[key];
    if (existing == null) {
      byKey[key] = parsed.toJson();
      return;
    }
    final localAt = _dateTime(existing['updated_at']);
    if (applyRemoteIfNewer(localAt, parsed.updatedAt)) {
      byKey[key] = parsed.toJson();
    }
  }

  static Map<String, dynamic> payloadToJson(Object record) {
    if (record is Feeding) return feedingToJson(record);
    if (record is SleepSession) return sleepToJson(record);
    if (record is Diaper) return diaperToJson(record);
    if (record is WeightEntry) return weightToJson(record);
    if (record is HeightEntry) return heightToJson(record);
    if (record is WaterEntry) return waterToJson(record);
    if (record is Note) return noteToJson(record);
    if (record is Symptom) return symptomToJson(record);
    if (record is Medication) return medicationToJson(record);
    if (record is Milestone) return milestoneToJson(record);
    if (record is Vaccine) return vaccineToJson(record);
    if (record is Appointment) return appointmentToJson(record);
    if (record is MotherMeal) return motherMealToJson(record);
    if (record is MotherWater) return motherWaterToJson(record);
    if (record is MotherWalk) return motherWalkToJson(record);
    if (record is MotherSleep) return motherSleepToJson(record);
    if (record is BabyProfile) return babyProfileToJson(record);
    if (record is SolidFood) return solidFoodToJson(record);
    if (record is CareOrigin) return careOriginToJson(record);
    if (record is CrecheIntake) return crecheIntakeToJson(record);
    if (record is CrecheStock) return crecheStockToJson(record);
    throw ArgumentError('Unsupported record ${record.runtimeType}');
  }

  static Object payloadFromJson(String collection, dynamic raw) {
    switch (collection) {
      case SyncCollections.feeding:
        return feedingFromJson(raw);
      case SyncCollections.sleep:
        return sleepFromJson(raw);
      case SyncCollections.diaper:
        return diaperFromJson(raw);
      case SyncCollections.weight:
        return weightFromJson(raw);
      case SyncCollections.height:
        return heightFromJson(raw);
      case SyncCollections.water:
        return waterFromJson(raw);
      case SyncCollections.notes:
        return noteFromJson(raw);
      case SyncCollections.symptom:
        return symptomFromJson(raw);
      case SyncCollections.medication:
        return medicationFromJson(raw);
      case SyncCollections.milestone:
        return milestoneFromJson(raw);
      case SyncCollections.vaccine:
        return vaccineFromJson(raw);
      case SyncCollections.appointment:
        return appointmentFromJson(raw);
      case SyncCollections.motherMeal:
        return motherMealFromJson(raw);
      case SyncCollections.motherWater:
        return motherWaterFromJson(raw);
      case SyncCollections.motherWalk:
        return motherWalkFromJson(raw);
      case SyncCollections.motherSleep:
        return motherSleepFromJson(raw);
      case SyncCollections.babyProfile:
        return babyProfileFromJson(raw);
      case SyncCollections.solidFood:
        return solidFoodFromJson(raw);
      case SyncCollections.careOrigin:
        return careOriginFromJson(raw);
      case SyncCollections.crecheIntake:
        return crecheIntakeFromJson(raw);
      case SyncCollections.crecheStock:
        return crecheStockFromJson(raw);
      default:
        throw ArgumentError('Unknown collection $collection');
    }
  }

  static Map<String, dynamic> feedingToJson(Feeding value) {
    return {
      'id': value.id,
      'kind': value.kind.name,
      'side': value.side.name,
      'durationSeconds': value.durationSeconds,
      'quantityMl': value.quantityMl,
      'at': _dateToJson(value.at),
      'notes': value.notes,
      'babyId': value.babyId,
    };
  }

  static Feeding feedingFromJson(dynamic raw) {
    final json = _asJsonMap(raw);
    return Feeding(
      id: _string(json['id']),
      kind: _enumFromName(FeedingKind.values, json['kind']),
      side: _enumFromName(BreastSide.values, json['side']),
      durationSeconds: _int(json['durationSeconds']),
      quantityMl: _intOrNull(json['quantityMl']),
      at: _dateTime(json['at']),
      notes: _stringOrEmpty(json['notes']),
      babyId: _stringOrEmpty(json['babyId']),
    );
  }

  static Map<String, dynamic> sleepToJson(SleepSession value) {
    return {
      'id': value.id,
      'start': _dateToJson(value.start),
      'end': _dateToJsonOrNull(value.end),
      'quality': value.quality,
      'notes': value.notes,
      'babyId': value.babyId,
    };
  }

  static SleepSession sleepFromJson(dynamic raw) {
    final json = _asJsonMap(raw);
    return SleepSession(
      id: _string(json['id']),
      start: _dateTime(json['start']),
      end: _dateTimeOrNull(json['end']),
      quality: _intOrNull(json['quality']),
      notes: _stringOrEmpty(json['notes']),
      babyId: _stringOrEmpty(json['babyId']),
    );
  }

  static Map<String, dynamic> diaperToJson(Diaper value) {
    return {
      'id': value.id,
      'kind': value.kind.name,
      'at': _dateToJson(value.at),
      'wipesUsed': value.wipesUsed,
      'babyId': value.babyId,
    };
  }

  static Diaper diaperFromJson(dynamic raw) {
    final json = _asJsonMap(raw);
    final wipes = _intOrNull(json['wipesUsed']) ?? 1;
    return Diaper(
      id: _string(json['id']),
      kind: _enumFromName(DiaperKind.values, json['kind']),
      at: _dateTime(json['at']),
      wipesUsed: wipes < 0 ? 0 : wipes,
      babyId: _stringOrEmpty(json['babyId']),
    );
  }

  static Map<String, dynamic> weightToJson(WeightEntry value) {
    return {
      'id': value.id,
      'kg': value.kg,
      'subject': value.subject.name,
      'date': _dateToJson(value.date),
      'babyId': value.babyId,
    };
  }

  static WeightEntry weightFromJson(dynamic raw) {
    final json = _asJsonMap(raw);
    return WeightEntry(
      id: _string(json['id']),
      kg: _double(json['kg']),
      subject: _enumFromName(WeightSubject.values, json['subject']),
      date: _dateTime(json['date']),
      babyId: _stringOrEmpty(json['babyId']),
    );
  }

  static Map<String, dynamic> heightToJson(HeightEntry value) {
    return {
      'id': value.id,
      'cm': value.cm,
      'date': _dateToJson(value.date),
      'babyId': value.babyId,
    };
  }

  static HeightEntry heightFromJson(dynamic raw) {
    final json = _asJsonMap(raw);
    return HeightEntry(
      id: _string(json['id']),
      cm: _double(json['cm']),
      date: _dateTime(json['date']),
      babyId: _stringOrEmpty(json['babyId']),
    );
  }

  static Map<String, dynamic> waterToJson(WaterEntry value) {
    return {
      'id': value.id,
      'ml': value.ml,
      'at': _dateToJson(value.at),
      'babyId': value.babyId,
    };
  }

  static WaterEntry waterFromJson(dynamic raw) {
    final json = _asJsonMap(raw);
    return WaterEntry(
      id: _string(json['id']),
      ml: _int(json['ml']),
      at: _dateTime(json['at']),
      babyId: _stringOrEmpty(json['babyId']),
    );
  }

  static Map<String, dynamic> noteToJson(Note value) {
    return {
      'id': value.id,
      'text': value.text,
      'date': _dateToJson(value.date),
      'at': _dateToJson(value.at),
      'linkedEntryId': value.linkedEntryId,
      'linkedKind': value.linkedKind.name,
      'babyId': value.babyId,
    };
  }

  static Note noteFromJson(dynamic raw) {
    final json = _asJsonMap(raw);
    return Note(
      id: _string(json['id']),
      text: _string(json['text']),
      date: _dateTime(json['date']),
      at: _dateTime(json['at']),
      linkedEntryId: _stringOrNull(json['linkedEntryId']),
      linkedKind: _enumFromName(NoteLinkKind.values, json['linkedKind']),
      babyId: _stringOrEmpty(json['babyId']),
    );
  }

  static Map<String, dynamic> symptomToJson(Symptom value) {
    return {
      'id': value.id,
      'kind': value.kind.name,
      'temperatureC': value.temperatureC,
      'notes': value.notes,
      'at': _dateToJson(value.at),
      'babyId': value.babyId,
    };
  }

  static Symptom symptomFromJson(dynamic raw) {
    final json = _asJsonMap(raw);
    return Symptom(
      id: _string(json['id']),
      kind: _enumFromName(SymptomKind.values, json['kind']),
      temperatureC: _doubleOrNull(json['temperatureC']),
      notes: _stringOrEmpty(json['notes']),
      at: _dateTime(json['at']),
      babyId: _stringOrEmpty(json['babyId']),
    );
  }

  static Map<String, dynamic> medicationToJson(Medication value) {
    return {
      'id': value.id,
      'name': value.name,
      'dose': value.dose,
      'unit': value.unit.name,
      'reason': value.reason,
      'at': _dateToJson(value.at),
      'nextDoseAt': _dateToJsonOrNull(value.nextDoseAt),
      'notes': value.notes,
      'reminderEnabled': value.reminderEnabled,
      'reminderMinutes': value.reminderMinutes,
      'repeatDaily': value.repeatDaily,
      'reminderId': value.reminderId,
      'babyId': value.babyId,
    };
  }

  static Medication medicationFromJson(dynamic raw) {
    final json = _asJsonMap(raw);
    return Medication(
      id: _string(json['id']),
      name: _string(json['name']),
      dose: _double(json['dose']),
      unit: _enumFromName(DoseUnit.values, json['unit']),
      reason: _string(json['reason']),
      at: _dateTime(json['at']),
      nextDoseAt: _dateTimeOrNull(json['nextDoseAt']),
      notes: _stringOrEmpty(json['notes']),
      reminderEnabled: _bool(json['reminderEnabled']),
      reminderMinutes: _intOrNull(json['reminderMinutes']),
      repeatDaily: _bool(json['repeatDaily'], orElse: true),
      reminderId: _intOrNull(json['reminderId']),
      babyId: _stringOrEmpty(json['babyId']),
    );
  }

  static Map<String, dynamic> milestoneToJson(Milestone value) {
    return {
      'id': value.id,
      'title': value.title,
      'at': _dateToJson(value.at),
      'notes': value.notes,
      'photoPath': value.photoPath,
      'category': value.category.name,
      'babyId': value.babyId,
    };
  }

  static Milestone milestoneFromJson(dynamic raw) {
    final json = _asJsonMap(raw);
    return Milestone(
      id: _string(json['id']),
      title: _string(json['title']),
      at: _dateTime(json['at']),
      notes: _stringOrEmpty(json['notes']),
      photoPath: _stringOrNull(json['photoPath']),
      category: _enumFromName(MilestoneCategory.values, json['category']),
      babyId: _stringOrEmpty(json['babyId']),
    );
  }

  static Map<String, dynamic> vaccineToJson(Vaccine value) {
    return {
      'id': value.id,
      'name': value.name,
      'scheduledDate': _dateToJson(value.scheduledDate),
      'givenDate': _dateToJsonOrNull(value.givenDate),
      'notes': value.notes,
      'reminderOn': value.reminderOn,
      'babyId': value.babyId,
    };
  }

  static Vaccine vaccineFromJson(dynamic raw) {
    final json = _asJsonMap(raw);
    return Vaccine(
      id: _string(json['id']),
      name: _string(json['name']),
      scheduledDate: _dateTime(json['scheduledDate']),
      givenDate: _dateTimeOrNull(json['givenDate']),
      notes: _stringOrEmpty(json['notes']),
      reminderOn: _bool(json['reminderOn'], orElse: true),
      babyId: _stringOrEmpty(json['babyId']),
    );
  }

  static Map<String, dynamic> appointmentToJson(Appointment value) {
    return {
      'id': value.id,
      'title': value.title,
      'at': _dateToJson(value.at),
      'place': value.place,
      'notes': value.notes,
      'reminderOn': value.reminderOn,
      'babyId': value.babyId,
    };
  }

  static Appointment appointmentFromJson(dynamic raw) {
    final json = _asJsonMap(raw);
    return Appointment(
      id: _string(json['id']),
      title: _string(json['title']),
      at: _dateTime(json['at']),
      place: _stringOrEmpty(json['place']),
      notes: _stringOrEmpty(json['notes']),
      reminderOn: _bool(json['reminderOn'], orElse: true),
      babyId: _stringOrEmpty(json['babyId']),
    );
  }

  static Map<String, dynamic> motherMealToJson(MotherMeal value) {
    return {
      'id': value.id,
      'at': _dateToJson(value.at),
      'description': value.description,
      'kcal': value.kcal,
      'mealType': value.mealType.name,
    };
  }

  static MotherMeal motherMealFromJson(dynamic raw) {
    final json = _asJsonMap(raw);
    return MotherMeal(
      id: _string(json['id']),
      at: _dateTime(json['at']),
      description: _string(json['description']),
      kcal: _intOrNull(json['kcal']),
      mealType: _enumFromName(MealType.values, json['mealType']),
    );
  }

  static Map<String, dynamic> motherWaterToJson(MotherWater value) {
    return {'id': value.id, 'ml': value.ml, 'at': _dateToJson(value.at)};
  }

  static MotherWater motherWaterFromJson(dynamic raw) {
    final json = _asJsonMap(raw);
    return MotherWater(
      id: _string(json['id']),
      ml: _int(json['ml']),
      at: _dateTime(json['at']),
    );
  }

  static Map<String, dynamic> motherWalkToJson(MotherWalk value) {
    return {
      'id': value.id,
      'startedAt': _dateToJson(value.startedAt),
      'endedAt': _dateToJson(value.endedAt),
      'distanceKm': value.distanceKm,
      'durationSeconds': value.durationSeconds,
      'source': value.source.name,
      'points': [for (final point in value.points) walkPointToJson(point)],
      'notes': value.notes,
    };
  }

  static MotherWalk motherWalkFromJson(dynamic raw) {
    final json = _asJsonMap(raw);
    return MotherWalk(
      id: _string(json['id']),
      startedAt: _dateTime(json['startedAt']),
      endedAt: _dateTime(json['endedAt']),
      distanceKm: _double(json['distanceKm']),
      durationSeconds: _int(json['durationSeconds']),
      source: _enumFromName(WalkSource.values, json['source']),
      points: walkPointsFromJson(json['points']),
      notes: _stringOrEmpty(json['notes']),
    );
  }

  static Map<String, dynamic> walkPointToJson(WalkPoint value) {
    return {
      'latitude': value.latitude,
      'longitude': value.longitude,
      'at': _dateToJson(value.at),
      'accuracyMeters': value.accuracyMeters,
    };
  }

  static List<WalkPoint> walkPointsFromJson(dynamic raw) {
    if (raw == null) return const [];
    if (raw is! List) return const [];
    final points = <WalkPoint>[];
    for (final item in raw) {
      final parsed = walkPointFromJson(item);
      if (parsed != null) points.add(parsed);
    }
    return points;
  }

  static WalkPoint? walkPointFromJson(dynamic raw) {
    if (raw is! Map) return null;
    final json = _asJsonMap(raw);
    final lat = json['latitude'] ?? json['lat'];
    final lng = json['longitude'] ?? json['lng'];
    final at = json['at'];
    if (lat is! num || lng is! num || at == null) return null;
    final acc = json['accuracyMeters'] ?? json['acc'];
    return WalkPoint(
      latitude: lat.toDouble(),
      longitude: lng.toDouble(),
      at: _dateTime(at),
      accuracyMeters: acc is num ? acc.toDouble() : null,
    );
  }

  static Map<String, dynamic> motherSleepToJson(MotherSleep value) {
    return {
      'id': value.id,
      'startAt': _dateToJson(value.startAt),
      'endAt': _dateToJsonOrNull(value.endAt),
      'quality': value.quality?.name,
      'notes': value.notes,
    };
  }

  static MotherSleep motherSleepFromJson(dynamic raw) {
    final json = _asJsonMap(raw);
    return MotherSleep(
      id: _string(json['id']),
      startAt: _dateTime(json['startAt']),
      endAt: _dateTimeOrNull(json['endAt']),
      quality: json['quality'] == null
          ? null
          : _enumFromName(MotherSleepQuality.values, json['quality']),
      notes: _stringOrEmpty(json['notes']),
    );
  }

  static Map<String, dynamic> babyProfileToJson(BabyProfile value) {
    return {
      'id': value.id,
      'name': value.name,
      'birthDate': _dateToJson(value.birthDate),
      'sex': value.sex.name,
      'dueDate': _dateToJsonOrNull(value.dueDate),
      'gestationalWeeks': value.gestationalWeeks,
      'photoPath': value.photoPath,
      'familyId': value.familyId,
    };
  }

  static BabyProfile babyProfileFromJson(dynamic raw) {
    final json = _asJsonMap(raw);
    return BabyProfile(
      id: _string(json['id']),
      name: _stringOrEmpty(json['name']),
      birthDate: _dateTime(json['birthDate']),
      sex: _enumFromName(BabySex.values, json['sex']),
      dueDate: _dateTimeOrNull(json['dueDate']),
      gestationalWeeks: _intOrNull(json['gestationalWeeks']),
      photoPath: _stringOrNull(json['photoPath']),
      familyId: _stringOrNull(json['familyId']),
    );
  }

  static Map<String, dynamic> solidFoodToJson(SolidFood value) {
    return {
      'id': value.id,
      'food': value.food,
      'group': value.group.name,
      'texture': value.texture.name,
      'amount': value.amount,
      'amountUnit': value.amountUnit.name,
      'reaction': value.reaction.name,
      'notes': value.notes,
      'at': _dateToJson(value.at),
      'babyId': value.babyId,
    };
  }

  static SolidFood solidFoodFromJson(dynamic raw) {
    final json = _asJsonMap(raw);
    return SolidFood(
      id: _string(json['id']),
      food: _string(json['food']),
      group: _enumFromName(SolidFoodGroup.values, json['group']),
      texture: _enumFromName(SolidTexture.values, json['texture']),
      amount: _intOrNull(json['amount']),
      amountUnit: _enumFromName(SolidAmountUnit.values, json['amountUnit']),
      reaction: _enumFromName(SolidReaction.values, json['reaction']),
      notes: _stringOrEmpty(json['notes']),
      at: _dateTime(json['at']),
      babyId: _stringOrEmpty(json['babyId']),
    );
  }

  static Map<String, dynamic> careOriginToJson(CareOrigin value) {
    return {
      'id': value.id,
      'recordId': value.recordId,
      'mood': value.mood?.name,
      'activity': value.activity,
      'babyId': value.babyId,
    };
  }

  static CareOrigin careOriginFromJson(dynamic raw) {
    final json = _asJsonMap(raw);
    final moodRaw = json['mood'];
    return CareOrigin(
      id: _string(json['id']),
      recordId: _string(json['recordId']),
      mood: moodRaw == null ? null : _enumFromName(CrecheMood.values, moodRaw),
      activity: _stringOrEmpty(json['activity']),
      babyId: _stringOrEmpty(json['babyId']),
    );
  }

  static Map<String, dynamic> crecheIntakeToJson(CrecheIntake value) {
    return {
      'id': value.id,
      'day': _dateToJson(value.day),
      'lastFeedAt': _dateToJson(value.lastFeedAt),
      'lastFeedKind': value.lastFeedKind.name,
      'nightSleep': value.nightSleep,
      'medsAllergies': value.medsAllergies,
      'dayNotes': value.dayNotes,
      'babyId': value.babyId,
    };
  }

  static CrecheIntake crecheIntakeFromJson(dynamic raw) {
    final json = _asJsonMap(raw);
    return CrecheIntake(
      id: _string(json['id']),
      day: _dateTime(json['day']),
      lastFeedAt: _dateTime(json['lastFeedAt']),
      lastFeedKind: _enumFromName(CrecheFeedKind.values, json['lastFeedKind']),
      nightSleep: _stringOrEmpty(json['nightSleep']),
      medsAllergies: _stringOrEmpty(json['medsAllergies']),
      dayNotes: _stringOrEmpty(json['dayNotes']),
      babyId: _stringOrEmpty(json['babyId']),
    );
  }

  static Map<String, dynamic> crecheStockToJson(CrecheStock value) {
    return {
      'id': value.id,
      'diapers': value.diapers,
      'wipes': value.wipes,
      'milk': value.milk,
      'milkUnit': value.milkUnit.name,
      'babyId': value.babyId,
    };
  }

  static CrecheStock crecheStockFromJson(dynamic raw) {
    final json = _asJsonMap(raw);
    return CrecheStock(
      id: _string(json['id']),
      diapers: _int(json['diapers']),
      wipes: _int(json['wipes']),
      milk: _int(json['milk']),
      milkUnit: _enumFromName(CrecheMilkUnit.values, json['milkUnit']),
      babyId: _stringOrEmpty(json['babyId']),
    );
  }
}

Map<String, dynamic> _asJsonMap(dynamic raw) {
  if (raw is Map<String, dynamic>) return raw;
  if (raw is Map) {
    return {for (final entry in raw.entries) entry.key.toString(): entry.value};
  }
  throw FormatException('Expected JSON object, got ${raw.runtimeType}');
}

String _dateToJson(DateTime value) => value.toIso8601String();

String? _dateToJsonOrNull(DateTime? value) =>
    value == null ? null : _dateToJson(value);

DateTime _dateTime(dynamic raw) {
  if (raw is DateTime) return raw;
  if (raw is String) return DateTime.parse(raw);
  if (raw is int) return DateTime.fromMillisecondsSinceEpoch(raw);
  if (raw is num) return DateTime.fromMillisecondsSinceEpoch(raw.toInt());
  throw FormatException('Expected DateTime, got ${raw.runtimeType}');
}

DateTime? _dateTimeOrNull(dynamic raw) => raw == null ? null : _dateTime(raw);

String _string(dynamic raw) {
  if (raw is String) return raw;
  throw FormatException('Expected String, got ${raw.runtimeType}');
}

String _stringOrEmpty(dynamic raw) {
  if (raw == null) return '';
  return _string(raw);
}

String? _stringOrNull(dynamic raw) {
  if (raw == null) return null;
  return _string(raw);
}

bool _bool(dynamic raw, {bool orElse = false}) {
  if (raw == null) return orElse;
  if (raw is bool) return raw;
  throw FormatException('Expected bool, got ${raw.runtimeType}');
}

int _int(dynamic raw) {
  if (raw is int) return raw;
  if (raw is num) return raw.toInt();
  throw FormatException('Expected int, got ${raw.runtimeType}');
}

int? _intOrNull(dynamic raw) => raw == null ? null : _int(raw);

double _double(dynamic raw) {
  if (raw is num) return raw.toDouble();
  throw FormatException('Expected number, got ${raw.runtimeType}');
}

double? _doubleOrNull(dynamic raw) => raw == null ? null : _double(raw);

T _enumFromName<T extends Enum>(List<T> values, dynamic raw) {
  if (raw is T) return raw;
  if (raw is String) {
    for (final value in values) {
      if (value.name == raw) return value;
    }
  }
  throw FormatException('Unknown enum value: $raw');
}
