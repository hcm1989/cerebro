import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:hive/hive.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import '../config/supabase_config.dart';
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
import 'attribution.dart';
import 'auth_service.dart';
import 'family_service.dart';
import 'hive_boxes.dart';
import 'hive_service.dart';
import 'remote_mappers.dart';

enum SyncStatus { synced, syncing, offline, signedOut, error }

/// Hive-first family sync. UI still reads and writes Hive only.
class SyncService {
  SyncService({
    SupabaseClient? client,
    AuthService? auth,
    FamilyService? family,
    Box<SyncMeta>? recordSyncBox,
    Box<dynamic>? settingsBox,
    AuthUser? Function()? currentUser,
    Future<List<ConnectivityResult>> Function()? checkConnectivity,
    Stream<List<ConnectivityResult>>? connectivityChanges,
    Duration debounce = const Duration(milliseconds: 500),
  }) : _clientOverride = client,
       _authOverride = auth,
       _familyOverride = family,
       _recordSyncOverride = recordSyncBox,
       _settingsOverride = settingsBox,
       _currentUserFn = currentUser,
       _checkConnectivityFn = checkConnectivity,
       _connectivityChangesOverride = connectivityChanges,
       _debounceDuration = debounce;

  static const lastPullKey = 'syncLastPull';
  static const lastPullFamilyKey = 'syncLastPullFamilyId';

  final SupabaseClient? _clientOverride;
  final AuthService? _authOverride;
  final FamilyService? _familyOverride;
  final Box<SyncMeta>? _recordSyncOverride;
  final Box<dynamic>? _settingsOverride;
  final AuthUser? Function()? _currentUserFn;
  final Future<List<ConnectivityResult>> Function()? _checkConnectivityFn;
  final Stream<List<ConnectivityResult>>? _connectivityChangesOverride;
  final Duration _debounceDuration;

  final _statusController = StreamController<SyncStatus>.broadcast();

  SyncStatus _status = SyncStatus.signedOut;
  bool _disposed = false;
  bool _started = false;
  bool _syncing = false;
  bool _syncQueued = false;
  Timer? _debounce;
  StreamSubscription<AuthUser?>? _authSub;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  StreamSubscription<BoxEvent>? _metaSub;
  StreamSubscription<BoxEvent>? _familySub;
  RealtimeChannel? _channel;
  String? _subscribedFamilyId;

  SyncStatus get status => _status;

  Stream<SyncStatus> get statusChanges => _statusController.stream;

  /// Last write wins on `updated_at`. Same collection+record_id is never duplicated.
  static bool applyLastWriteWins(
    Map<String, Map<String, dynamic>> byKey,
    Map<String, dynamic> incoming,
  ) {
    final parsed = RemoteDocument.fromJson(incoming);
    final key = parsed.documentKey;
    final existing = byKey[key];
    if (existing == null) {
      byKey[key] = parsed.toJson();
      return true;
    }
    final local = RemoteDocument.fromJson(existing);
    if (!applyRemoteIfNewer(local.updatedAt, parsed.updatedAt)) {
      return false;
    }
    byKey[key] = parsed.toJson();
    return true;
  }

  void start() {
    if (_disposed || _started) return;
    _started = true;
    _listenAuth();
    _listenConnectivity();
    _listenLocalWrites();
    unawaited(_refreshStatusAndSync());
  }

  Future<void> syncNow() async {
    if (_disposed) return;
    if (_syncing) {
      _syncQueued = true;
      return;
    }
    _syncing = true;
    try {
      do {
        _syncQueued = false;
        await _syncOnce();
      } while (_syncQueued && !_disposed);
    } finally {
      _syncing = false;
    }
  }

  /// Applies a remote row into Hive using last-write-wins. Returns whether it wrote.
  bool applyRemoteDocument(RemoteDocument doc) {
    if (doc.recordId.isEmpty || doc.collection.isEmpty) return false;
    if (!SyncCollections.all.contains(doc.collection)) return false;

    final metas = _syncBox;
    final localMeta = metas?.get(doc.recordId);
    if (localMeta != null &&
        localMeta.collection == doc.collection &&
        !applyRemoteIfNewer(localMeta.updatedAt, doc.updatedAt)) {
      return false;
    }

    if (doc.deleted) {
      _deleteLocal(doc.collection, doc.recordId);
    } else {
      try {
        final record = RemoteMappers.payloadFromJson(
          doc.collection,
          doc.payload,
        );
        _putLocal(doc.collection, record);
      } catch (_) {
        return false;
      }
    }

    metas?.put(
      doc.recordId,
      SyncMeta(
        id: doc.recordId,
        collection: doc.collection,
        updatedAt: doc.updatedAt,
        createdById: doc.createdBy,
        createdByName: doc.createdByName.isNotEmpty
            ? doc.createdByName
            : _nameFor(doc.createdBy),
        deleted: doc.deleted,
        dirty: false,
      ),
    );
    return true;
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _debounce?.cancel();
    _authSub?.cancel();
    _connectivitySub?.cancel();
    _metaSub?.cancel();
    _familySub?.cancel();
    unawaited(_unsubscribe());
    unawaited(_statusController.close());
  }

  AuthService get _authService => _authOverride ?? AuthService(client: _client);

  AuthUser? get _user {
    final fn = _currentUserFn;
    if (fn != null) return fn();
    try {
      return _authService.currentUser;
    } catch (_) {
      return null;
    }
  }

  bool get _configured {
    if (_clientOverride != null) return true;
    return SupabaseConfig.isConfigured;
  }

  SupabaseClient? get _client {
    if (_clientOverride != null) return _clientOverride;
    return SupabaseConfig.clientOrNull();
  }

  String? get _familyId {
    final cached = _familyOverride?.cachedFamily?.id;
    if (cached != null && cached.isNotEmpty) return cached;
    try {
      if (Hive.isBoxOpen(HiveService.familiesBox)) {
        final family = HiveBoxes.families.get(HiveService.currentFamilyKey);
        if (family != null && family.id.isNotEmpty) return family.id;
      }
    } catch (_) {}
    final stored = _settings?.get(HiveService.familyIdKey);
    if (stored is String && stored.isNotEmpty) return stored;
    return null;
  }

  Box<SyncMeta>? get _syncBox {
    if (_recordSyncOverride != null) return _recordSyncOverride;
    try {
      if (!Hive.isBoxOpen(HiveService.recordSyncBox)) return null;
      return HiveBoxes.recordSync;
    } catch (_) {
      return null;
    }
  }

  Box<dynamic>? get _settings {
    if (_settingsOverride != null) return _settingsOverride;
    try {
      if (!Hive.isBoxOpen(HiveService.settingsBox)) return null;
      return HiveBoxes.settings;
    } catch (_) {
      return null;
    }
  }

  void _listenAuth() {
    try {
      _authSub = _authService.authStateChanges.listen((_) {
        unawaited(_refreshStatusAndSync());
      }, onError: (_, _) {});
    } catch (_) {}
  }

  void _listenConnectivity() {
    final injected = _connectivityChangesOverride;
    if (injected != null) {
      _connectivitySub = injected.listen((_) {
        unawaited(_refreshStatusAndSync());
      }, onError: (_, _) {});
      return;
    }
    try {
      _connectivitySub = Connectivity().onConnectivityChanged.listen((_) {
        unawaited(_refreshStatusAndSync());
      }, onError: (_, _) {});
    } catch (_) {}
  }

  void _listenLocalWrites() {
    try {
      if (Hive.isBoxOpen(HiveService.recordSyncBox)) {
        _metaSub = HiveBoxes.recordSync.watch().listen((event) {
          final value = event.value;
          if (value is SyncMeta && value.dirty) {
            _scheduleSync();
          }
        });
      }
    } catch (_) {}
    try {
      if (Hive.isBoxOpen(HiveService.familiesBox)) {
        _familySub = HiveBoxes.families
            .watch(key: HiveService.currentFamilyKey)
            .listen((_) {
              unawaited(_refreshStatusAndSync());
            });
      }
    } catch (_) {}
  }

  void _scheduleSync() {
    if (_disposed) return;
    if (!_configured || _user == null) return;
    _debounce?.cancel();
    _debounce = Timer(_debounceDuration, () {
      unawaited(syncNow());
    });
  }

  Future<void> _refreshStatusAndSync() async {
    if (_disposed) return;
    if (!_configured || _user == null) {
      _setStatus(SyncStatus.signedOut);
      await _unsubscribe();
      return;
    }
    if (!await _isOnline()) {
      _setStatus(SyncStatus.offline);
      await _unsubscribe();
      return;
    }
    _scheduleSync();
  }

  Future<void> _syncOnce() async {
    if (!_configured || _user == null) {
      _setStatus(SyncStatus.signedOut);
      await _unsubscribe();
      return;
    }
    if (!await _isOnline()) {
      _setStatus(SyncStatus.offline);
      await _unsubscribe();
      return;
    }

    final client = _client;
    final familyId = _familyId;
    if (client == null) {
      _setStatus(SyncStatus.signedOut);
      return;
    }
    if (familyId == null || familyId.isEmpty) {
      await _unsubscribe();
      _setStatus(SyncStatus.synced);
      return;
    }

    _setStatus(SyncStatus.syncing);
    try {
      await _ensureRealtime(client, familyId);
      final pulledMax = await _pull(client, familyId);
      _markUntrackedDirty();
      final pushedMax = await _push(client, familyId);
      final newest = _maxTime(pulledMax, pushedMax);
      if (newest != null) _writeLastPull(familyId, newest);
      if (!_disposed) _setStatus(SyncStatus.synced);
    } catch (_) {
      if (!_disposed) _setStatus(SyncStatus.error);
    }
  }

  Future<DateTime?> _pull(SupabaseClient client, String familyId) async {
    final since = _readLastPull(familyId);
    var query = client.from('records').select().eq('family_id', familyId);
    if (since != null) {
      query = query.gt('updated_at', since.toUtc().toIso8601String());
    }
    final rows = await query.order('updated_at');
    DateTime? maxAt = since;
    for (final raw in rows) {
      final doc = documentFromRow(raw);
      if (doc == null) continue;
      applyRemoteDocument(doc);
      maxAt = _maxTime(maxAt, doc.updatedAt);
    }
    return maxAt;
  }

  Future<DateTime?> _push(SupabaseClient client, String familyId) async {
    final metas = _syncBox;
    if (metas == null) return null;
    final dirty = metas.values.where((meta) => meta.dirty).toList();
    if (dirty.isEmpty) return null;

    DateTime? maxAt;
    for (final meta in dirty) {
      if (!SyncCollections.all.contains(meta.collection)) continue;
      final local = meta.deleted ? null : _getLocal(meta.collection, meta.id);
      final deleted = meta.deleted || local == null;
      // Saved MotherWalk documents only; GPS is not live-streamed.
      final payload = local == null
          ? <String, dynamic>{}
          : RemoteMappers.payloadToJson(local);
      await client.from('records').upsert({
        'family_id': familyId,
        'collection': meta.collection,
        'record_id': meta.id,
        'updated_at': meta.updatedAt.toUtc().toIso8601String(),
        'created_by': meta.createdById,
        'created_by_name': meta.createdByName,
        'payload': payload,
        'deleted': deleted,
      }, onConflict: 'family_id,collection,record_id');
      metas.put(meta.id, meta.copyWith(dirty: false, deleted: deleted));
      maxAt = _maxTime(maxAt, meta.updatedAt);
    }
    return maxAt;
  }

  Future<void> _ensureRealtime(SupabaseClient client, String familyId) async {
    if (_subscribedFamilyId == familyId && _channel != null) return;
    await _unsubscribe();
    final channel = client.channel('records-family-$familyId');
    channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'records',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'family_id',
        value: familyId,
      ),
      callback: (payload) {
        _onRealtime(payload);
      },
    );
    channel.subscribe();
    _channel = channel;
    _subscribedFamilyId = familyId;
  }

  void _onRealtime(PostgresChangePayload payload) {
    Map<String, dynamic> row;
    if (payload.eventType == PostgresChangeEvent.delete) {
      row = Map<String, dynamic>.from(payload.oldRecord);
      row['deleted'] = true;
    } else {
      row = Map<String, dynamic>.from(payload.newRecord);
    }
    final familyId = row['family_id']?.toString();
    if (familyId != null &&
        familyId.isNotEmpty &&
        _familyId != null &&
        familyId != _familyId) {
      return;
    }
    final doc = documentFromRow(row);
    if (doc != null) {
      applyRemoteDocument(doc);
    }
    _scheduleSync();
  }

  Future<void> _unsubscribe() async {
    final channel = _channel;
    _channel = null;
    _subscribedFamilyId = null;
    if (channel == null) return;
    final client = _client;
    try {
      if (client != null) {
        await client.removeChannel(channel);
      } else {
        await channel.unsubscribe();
      }
    } catch (_) {}
  }

  void _markUntrackedDirty() {
    final metas = _syncBox;
    if (metas == null) return;
    _forEachLocalRecord((collection, id, _) {
      if (id.isEmpty || metas.containsKey(id)) return;
      metas.put(
        id,
        SyncMeta(
          id: id,
          collection: collection,
          updatedAt: DateTime.now().toUtc(),
          createdById: _user?.id ?? '',
          createdByName: Attribution.nameOf(_user),
          dirty: true,
        ),
      );
    });
  }

  Future<bool> _isOnline() async {
    try {
      final results = _checkConnectivityFn != null
          ? await _checkConnectivityFn()
          : await Connectivity().checkConnectivity();
      if (results.isEmpty) return false;
      return results.any((result) => result != ConnectivityResult.none);
    } catch (_) {
      return false;
    }
  }

  DateTime? _readLastPull(String familyId) {
    final box = _settings;
    if (box == null) return null;
    if (box.get(lastPullFamilyKey) != familyId) return null;
    final raw = box.get(lastPullKey);
    if (raw is DateTime) return raw.toUtc();
    if (raw is String && raw.isNotEmpty) return DateTime.tryParse(raw)?.toUtc();
    return null;
  }

  void _writeLastPull(String familyId, DateTime at) {
    final box = _settings;
    if (box == null) return;
    box.put(lastPullKey, at.toUtc().toIso8601String());
    box.put(lastPullFamilyKey, familyId);
  }

  String _nameFor(String userId) {
    if (userId.isEmpty) return '';
    final members = _familyOverride?.cachedMembers ?? const [];
    for (final member in members) {
      if (member.userId == userId && member.displayName.isNotEmpty) {
        return member.displayName;
      }
    }
    return '';
  }

  void _setStatus(SyncStatus next) {
    if (_disposed || _status == next) return;
    _status = next;
    if (!_statusController.isClosed) {
      _statusController.add(next);
    }
  }

  static DateTime? _maxTime(DateTime? a, DateTime? b) {
    if (a == null) return b;
    if (b == null) return a;
    return b.toUtc().isAfter(a.toUtc()) ? b : a;
  }

  static RemoteDocument? documentFromRow(Map<dynamic, dynamic> row) {
    try {
      final map = <String, dynamic>{
        for (final entry in row.entries) entry.key.toString(): entry.value,
      };
      final payload = map['payload'];
      if (payload is String && payload.isNotEmpty) {
        map['payload'] = jsonDecode(payload);
      }
      return RemoteDocument.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  void _putLocal(String collection, Object record) {
    switch (collection) {
      case SyncCollections.feeding:
        if (record is Feeding && Hive.isBoxOpen(HiveService.feedingsBox)) {
          HiveBoxes.feedings.put(record.id, record);
        }
      case SyncCollections.sleep:
        if (record is SleepSession && Hive.isBoxOpen(HiveService.sleepsBox)) {
          HiveBoxes.sleeps.put(record.id, record);
        }
      case SyncCollections.diaper:
        if (record is Diaper && Hive.isBoxOpen(HiveService.diapersBox)) {
          HiveBoxes.diapers.put(record.id, record);
        }
      case SyncCollections.weight:
        if (record is WeightEntry && Hive.isBoxOpen(HiveService.weightsBox)) {
          HiveBoxes.weights.put(record.id, record);
        }
      case SyncCollections.height:
        if (record is HeightEntry && Hive.isBoxOpen(HiveService.heightsBox)) {
          HiveBoxes.heights.put(record.id, record);
        }
      case SyncCollections.water:
        if (record is WaterEntry && Hive.isBoxOpen(HiveService.watersBox)) {
          HiveBoxes.waters.put(record.id, record);
        }
      case SyncCollections.notes:
        if (record is Note && Hive.isBoxOpen(HiveService.notesBox)) {
          HiveBoxes.notes.put(record.id, record);
        }
      case SyncCollections.symptom:
        if (record is Symptom && Hive.isBoxOpen(HiveService.symptomsBox)) {
          HiveBoxes.symptoms.put(record.id, record);
        }
      case SyncCollections.medication:
        if (record is Medication &&
            Hive.isBoxOpen(HiveService.medicationsBox)) {
          HiveBoxes.medications.put(record.id, record);
        }
      case SyncCollections.milestone:
        if (record is Milestone && Hive.isBoxOpen(HiveService.milestonesBox)) {
          HiveBoxes.milestones.put(record.id, record);
        }
      case SyncCollections.vaccine:
        if (record is Vaccine && Hive.isBoxOpen(HiveService.vaccinesBox)) {
          HiveBoxes.vaccines.put(record.id, record);
        }
      case SyncCollections.appointment:
        if (record is Appointment &&
            Hive.isBoxOpen(HiveService.appointmentsBox)) {
          HiveBoxes.appointments.put(record.id, record);
        }
      case SyncCollections.motherMeal:
        if (record is MotherMeal &&
            Hive.isBoxOpen(HiveService.motherMealsBox)) {
          HiveBoxes.motherMeals.put(record.id, record);
        }
      case SyncCollections.motherWater:
        if (record is MotherWater &&
            Hive.isBoxOpen(HiveService.motherWatersBox)) {
          HiveBoxes.motherWaters.put(record.id, record);
        }
      case SyncCollections.motherWalk:
        if (record is MotherWalk &&
            Hive.isBoxOpen(HiveService.motherWalksBox)) {
          HiveBoxes.motherWalks.put(record.id, record);
        }
      case SyncCollections.motherSleep:
        if (record is MotherSleep &&
            Hive.isBoxOpen(HiveService.motherSleepsBox)) {
          HiveBoxes.motherSleeps.put(record.id, record);
        }
      case SyncCollections.babyProfile:
        if (record is BabyProfile &&
            Hive.isBoxOpen(HiveService.babyProfilesBox)) {
          final id = record.id.trim().isEmpty
              ? HiveService.currentBabyProfileKey
              : record.id.trim();
          HiveBoxes.babyProfiles.put(id, record.copyWith(id: id));
        }
      case SyncCollections.solidFood:
        if (record is SolidFood && Hive.isBoxOpen(HiveService.solidFoodsBox)) {
          HiveBoxes.solidFoods.put(record.id, record);
        }
      case SyncCollections.careOrigin:
        if (record is CareOrigin &&
            Hive.isBoxOpen(HiveService.careOriginsBox)) {
          HiveBoxes.careOrigins.put(record.id, record);
        }
      case SyncCollections.crecheIntake:
        if (record is CrecheIntake &&
            Hive.isBoxOpen(HiveService.crecheIntakesBox)) {
          HiveBoxes.crecheIntakes.put(record.id, record);
        }
      case SyncCollections.crecheStock:
        if (record is CrecheStock &&
            Hive.isBoxOpen(HiveService.crecheStockBox)) {
          HiveBoxes.crecheStock.put(record.id, record);
        }
    }
  }

  Object? _getLocal(String collection, String id) {
    switch (collection) {
      case SyncCollections.feeding:
        return Hive.isBoxOpen(HiveService.feedingsBox)
            ? HiveBoxes.feedings.get(id)
            : null;
      case SyncCollections.sleep:
        return Hive.isBoxOpen(HiveService.sleepsBox)
            ? HiveBoxes.sleeps.get(id)
            : null;
      case SyncCollections.diaper:
        return Hive.isBoxOpen(HiveService.diapersBox)
            ? HiveBoxes.diapers.get(id)
            : null;
      case SyncCollections.weight:
        return Hive.isBoxOpen(HiveService.weightsBox)
            ? HiveBoxes.weights.get(id)
            : null;
      case SyncCollections.height:
        return Hive.isBoxOpen(HiveService.heightsBox)
            ? HiveBoxes.heights.get(id)
            : null;
      case SyncCollections.water:
        return Hive.isBoxOpen(HiveService.watersBox)
            ? HiveBoxes.waters.get(id)
            : null;
      case SyncCollections.notes:
        return Hive.isBoxOpen(HiveService.notesBox)
            ? HiveBoxes.notes.get(id)
            : null;
      case SyncCollections.symptom:
        return Hive.isBoxOpen(HiveService.symptomsBox)
            ? HiveBoxes.symptoms.get(id)
            : null;
      case SyncCollections.medication:
        return Hive.isBoxOpen(HiveService.medicationsBox)
            ? HiveBoxes.medications.get(id)
            : null;
      case SyncCollections.milestone:
        return Hive.isBoxOpen(HiveService.milestonesBox)
            ? HiveBoxes.milestones.get(id)
            : null;
      case SyncCollections.vaccine:
        return Hive.isBoxOpen(HiveService.vaccinesBox)
            ? HiveBoxes.vaccines.get(id)
            : null;
      case SyncCollections.appointment:
        return Hive.isBoxOpen(HiveService.appointmentsBox)
            ? HiveBoxes.appointments.get(id)
            : null;
      case SyncCollections.motherMeal:
        return Hive.isBoxOpen(HiveService.motherMealsBox)
            ? HiveBoxes.motherMeals.get(id)
            : null;
      case SyncCollections.motherWater:
        return Hive.isBoxOpen(HiveService.motherWatersBox)
            ? HiveBoxes.motherWaters.get(id)
            : null;
      case SyncCollections.motherWalk:
        return Hive.isBoxOpen(HiveService.motherWalksBox)
            ? HiveBoxes.motherWalks.get(id)
            : null;
      case SyncCollections.motherSleep:
        return Hive.isBoxOpen(HiveService.motherSleepsBox)
            ? HiveBoxes.motherSleeps.get(id)
            : null;
      case SyncCollections.babyProfile:
        if (!Hive.isBoxOpen(HiveService.babyProfilesBox)) return null;
        return HiveBoxes.babyProfiles.get(id);
      case SyncCollections.solidFood:
        return Hive.isBoxOpen(HiveService.solidFoodsBox)
            ? HiveBoxes.solidFoods.get(id)
            : null;
      case SyncCollections.careOrigin:
        return Hive.isBoxOpen(HiveService.careOriginsBox)
            ? HiveBoxes.careOrigins.get(id)
            : null;
      case SyncCollections.crecheIntake:
        return Hive.isBoxOpen(HiveService.crecheIntakesBox)
            ? HiveBoxes.crecheIntakes.get(id)
            : null;
      case SyncCollections.crecheStock:
        return Hive.isBoxOpen(HiveService.crecheStockBox)
            ? HiveBoxes.crecheStock.get(id)
            : null;
      default:
        return null;
    }
  }

  void _deleteLocal(String collection, String id) {
    switch (collection) {
      case SyncCollections.feeding:
        if (Hive.isBoxOpen(HiveService.feedingsBox)) {
          HiveBoxes.feedings.delete(id);
        }
      case SyncCollections.sleep:
        if (Hive.isBoxOpen(HiveService.sleepsBox)) {
          HiveBoxes.sleeps.delete(id);
        }
      case SyncCollections.diaper:
        if (Hive.isBoxOpen(HiveService.diapersBox)) {
          HiveBoxes.diapers.delete(id);
        }
      case SyncCollections.weight:
        if (Hive.isBoxOpen(HiveService.weightsBox)) {
          HiveBoxes.weights.delete(id);
        }
      case SyncCollections.height:
        if (Hive.isBoxOpen(HiveService.heightsBox)) {
          HiveBoxes.heights.delete(id);
        }
      case SyncCollections.water:
        if (Hive.isBoxOpen(HiveService.watersBox)) {
          HiveBoxes.waters.delete(id);
        }
      case SyncCollections.notes:
        if (Hive.isBoxOpen(HiveService.notesBox)) {
          HiveBoxes.notes.delete(id);
        }
      case SyncCollections.symptom:
        if (Hive.isBoxOpen(HiveService.symptomsBox)) {
          HiveBoxes.symptoms.delete(id);
        }
      case SyncCollections.medication:
        if (Hive.isBoxOpen(HiveService.medicationsBox)) {
          HiveBoxes.medications.delete(id);
        }
      case SyncCollections.milestone:
        if (Hive.isBoxOpen(HiveService.milestonesBox)) {
          HiveBoxes.milestones.delete(id);
        }
      case SyncCollections.vaccine:
        if (Hive.isBoxOpen(HiveService.vaccinesBox)) {
          HiveBoxes.vaccines.delete(id);
        }
      case SyncCollections.appointment:
        if (Hive.isBoxOpen(HiveService.appointmentsBox)) {
          HiveBoxes.appointments.delete(id);
        }
      case SyncCollections.motherMeal:
        if (Hive.isBoxOpen(HiveService.motherMealsBox)) {
          HiveBoxes.motherMeals.delete(id);
        }
      case SyncCollections.motherWater:
        if (Hive.isBoxOpen(HiveService.motherWatersBox)) {
          HiveBoxes.motherWaters.delete(id);
        }
      case SyncCollections.motherWalk:
        if (Hive.isBoxOpen(HiveService.motherWalksBox)) {
          HiveBoxes.motherWalks.delete(id);
        }
      case SyncCollections.motherSleep:
        if (Hive.isBoxOpen(HiveService.motherSleepsBox)) {
          HiveBoxes.motherSleeps.delete(id);
        }
      case SyncCollections.babyProfile:
        if (Hive.isBoxOpen(HiveService.babyProfilesBox)) {
          HiveBoxes.babyProfiles.delete(id);
        }
      case SyncCollections.solidFood:
        if (Hive.isBoxOpen(HiveService.solidFoodsBox)) {
          HiveBoxes.solidFoods.delete(id);
        }
      case SyncCollections.careOrigin:
        if (Hive.isBoxOpen(HiveService.careOriginsBox)) {
          HiveBoxes.careOrigins.delete(id);
        }
      case SyncCollections.crecheIntake:
        if (Hive.isBoxOpen(HiveService.crecheIntakesBox)) {
          HiveBoxes.crecheIntakes.delete(id);
        }
      case SyncCollections.crecheStock:
        if (Hive.isBoxOpen(HiveService.crecheStockBox)) {
          HiveBoxes.crecheStock.delete(id);
        }
    }
  }

  void _forEachLocalRecord(
    void Function(String collection, String id, Object record) visit,
  ) {
    if (Hive.isBoxOpen(HiveService.feedingsBox)) {
      for (final record in HiveBoxes.feedings.values) {
        visit(SyncCollections.feeding, record.id, record);
      }
    }
    if (Hive.isBoxOpen(HiveService.sleepsBox)) {
      for (final record in HiveBoxes.sleeps.values) {
        visit(SyncCollections.sleep, record.id, record);
      }
    }
    if (Hive.isBoxOpen(HiveService.diapersBox)) {
      for (final record in HiveBoxes.diapers.values) {
        visit(SyncCollections.diaper, record.id, record);
      }
    }
    if (Hive.isBoxOpen(HiveService.weightsBox)) {
      for (final record in HiveBoxes.weights.values) {
        visit(SyncCollections.weight, record.id, record);
      }
    }
    if (Hive.isBoxOpen(HiveService.heightsBox)) {
      for (final record in HiveBoxes.heights.values) {
        visit(SyncCollections.height, record.id, record);
      }
    }
    if (Hive.isBoxOpen(HiveService.watersBox)) {
      for (final record in HiveBoxes.waters.values) {
        visit(SyncCollections.water, record.id, record);
      }
    }
    if (Hive.isBoxOpen(HiveService.notesBox)) {
      for (final record in HiveBoxes.notes.values) {
        visit(SyncCollections.notes, record.id, record);
      }
    }
    if (Hive.isBoxOpen(HiveService.symptomsBox)) {
      for (final record in HiveBoxes.symptoms.values) {
        visit(SyncCollections.symptom, record.id, record);
      }
    }
    if (Hive.isBoxOpen(HiveService.medicationsBox)) {
      for (final record in HiveBoxes.medications.values) {
        visit(SyncCollections.medication, record.id, record);
      }
    }
    if (Hive.isBoxOpen(HiveService.milestonesBox)) {
      for (final record in HiveBoxes.milestones.values) {
        visit(SyncCollections.milestone, record.id, record);
      }
    }
    if (Hive.isBoxOpen(HiveService.vaccinesBox)) {
      for (final record in HiveBoxes.vaccines.values) {
        visit(SyncCollections.vaccine, record.id, record);
      }
    }
    if (Hive.isBoxOpen(HiveService.appointmentsBox)) {
      for (final record in HiveBoxes.appointments.values) {
        visit(SyncCollections.appointment, record.id, record);
      }
    }
    if (Hive.isBoxOpen(HiveService.motherMealsBox)) {
      for (final record in HiveBoxes.motherMeals.values) {
        visit(SyncCollections.motherMeal, record.id, record);
      }
    }
    if (Hive.isBoxOpen(HiveService.motherWatersBox)) {
      for (final record in HiveBoxes.motherWaters.values) {
        visit(SyncCollections.motherWater, record.id, record);
      }
    }
    if (Hive.isBoxOpen(HiveService.motherWalksBox)) {
      for (final record in HiveBoxes.motherWalks.values) {
        visit(SyncCollections.motherWalk, record.id, record);
      }
    }
    if (Hive.isBoxOpen(HiveService.motherSleepsBox)) {
      for (final record in HiveBoxes.motherSleeps.values) {
        visit(SyncCollections.motherSleep, record.id, record);
      }
    }
    if (Hive.isBoxOpen(HiveService.babyProfilesBox)) {
      for (final record in HiveBoxes.babyProfiles.values) {
        visit(SyncCollections.babyProfile, record.id, record);
      }
    }
    if (Hive.isBoxOpen(HiveService.solidFoodsBox)) {
      for (final record in HiveBoxes.solidFoods.values) {
        visit(SyncCollections.solidFood, record.id, record);
      }
    }
    if (Hive.isBoxOpen(HiveService.careOriginsBox)) {
      for (final record in HiveBoxes.careOrigins.values) {
        visit(SyncCollections.careOrigin, record.id, record);
      }
    }
    if (Hive.isBoxOpen(HiveService.crecheIntakesBox)) {
      for (final record in HiveBoxes.crecheIntakes.values) {
        visit(SyncCollections.crecheIntake, record.id, record);
      }
    }
    if (Hive.isBoxOpen(HiveService.crecheStockBox)) {
      for (final record in HiveBoxes.crecheStock.values) {
        visit(SyncCollections.crecheStock, record.id, record);
      }
    }
  }
}
