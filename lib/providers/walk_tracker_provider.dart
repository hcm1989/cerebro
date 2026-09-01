import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../models/mother_walk.dart';
import '../services/hive_service.dart';
import '../services/location_client.dart';
import '../utils/walk_engine.dart';
import 'hive_providers.dart';

enum WalkPhase { idle, requesting, running, paused }

class WalkTrackerState {
  const WalkTrackerState({
    this.phase = WalkPhase.idle,
    this.startedAt,
    this.elapsed = Duration.zero,
    this.distanceKm = 0,
    this.pointCount = 0,
    this.recovered = false,
    this.draftLost = false,
  });

  final WalkPhase phase;
  final DateTime? startedAt;
  final Duration elapsed;
  final double distanceKm;
  final int pointCount;
  final bool recovered;
  final bool draftLost;

  bool get isActive =>
      phase == WalkPhase.running || phase == WalkPhase.paused;

  WalkTrackerState copyWith({
    WalkPhase? phase,
    DateTime? startedAt,
    Duration? elapsed,
    double? distanceKm,
    int? pointCount,
    bool? recovered,
    bool? draftLost,
    bool clearStartedAt = false,
  }) {
    return WalkTrackerState(
      phase: phase ?? this.phase,
      startedAt: clearStartedAt ? null : (startedAt ?? this.startedAt),
      elapsed: elapsed ?? this.elapsed,
      distanceKm: distanceKm ?? this.distanceKm,
      pointCount: pointCount ?? this.pointCount,
      recovered: recovered ?? this.recovered,
      draftLost: draftLost ?? this.draftLost,
    );
  }
}

final locationClientProvider = Provider<LocationClient>(
  (ref) => const GeolocatorLocationClient(),
);

/// On-device GPS tracking. Sync only happens after the walk is saved to Hive.
class WalkTrackerNotifier extends Notifier<WalkTrackerState> {
  static const maxDraftAge = Duration(hours: 12);

  WalkEngine? _engine;
  StreamSubscription<WalkPoint>? _positions;
  Timer? _tick;
  Timer? _persistTimer;

  LocationClient get _location => ref.read(locationClientProvider);

  Box<dynamic> get _settings => ref.read(settingsBoxProvider);

  @override
  WalkTrackerState build() {
    ref.onDispose(_tearDown);
    return _restoreDraft();
  }

  Future<LocationAccess> start() async {
    if (state.isActive) return LocationAccess.granted;
    state = state.copyWith(
      phase: WalkPhase.requesting,
      recovered: false,
      draftLost: false,
    );
    final access = await _location.requestAccess();
    if (access != LocationAccess.granted) {
      state = const WalkTrackerState();
      return access;
    }
    final now = DateTime.now();
    final engine = WalkEngine();
    engine.start(now);
    _engine = engine;
    _listenPositions();
    _startTimers();
    _persistDraft();
    _emit(recovered: false);
    return LocationAccess.granted;
  }

  void pause() {
    final engine = _engine;
    if (engine == null || engine.paused) return;
    engine.pause(DateTime.now());
    _positions?.cancel();
    _positions = null;
    _stopTimers();
    _persistDraft();
    _emit();
  }

  Future<LocationAccess> resume() async {
    final engine = _engine;
    if (engine == null || !engine.paused) {
      return state.isActive ? LocationAccess.granted : LocationAccess.denied;
    }
    final access = await _location.requestAccess();
    if (access != LocationAccess.granted) {
      _emit();
      return access;
    }
    engine.resume(DateTime.now());
    _listenPositions();
    _startTimers();
    _persistDraft();
    _emit(recovered: false);
    return LocationAccess.granted;
  }

  MotherWalk? finish({DateTime? endedAt, String notes = ''}) {
    final engine = _engine;
    if (engine == null) return null;
    final now = endedAt ?? DateTime.now();
    if (!engine.paused) {
      engine.pause(now);
    }
    _positions?.cancel();
    _positions = null;
    _stopTimers();
    _emit();
    return engine.toWalk(id: '', endedAt: now, notes: notes);
  }

  void discard() {
    _clearSession();
  }

  void saveCompleted() {
    _clearSession();
  }

  WalkTrackerState _restoreDraft() {
    final raw = _settings.get(HiveService.walkDraftKey);
    if (raw == null) return const WalkTrackerState();
    try {
      final decoded = raw is String ? jsonDecode(raw) : raw;
      if (decoded is! Map) {
        _clearDraft();
        return const WalkTrackerState(draftLost: true);
      }
      final savedAtMs = decoded['savedAt'];
      final savedAt = savedAtMs is num
          ? DateTime.fromMillisecondsSinceEpoch(savedAtMs.toInt())
          : null;
      if (savedAt == null ||
          DateTime.now().difference(savedAt) > maxDraftAge) {
        _clearDraft();
        return const WalkTrackerState(draftLost: true);
      }
      final engine = WalkEngine.fromJson(decoded['engine']);
      if (engine == null) {
        _clearDraft();
        return const WalkTrackerState(draftLost: true);
      }
      engine.paused = true;
      engine.runningSince = null;
      engine.lastAccepted = null;
      _engine = engine;
      _startTimers();
      return WalkTrackerState(
        phase: WalkPhase.paused,
        startedAt: engine.startedAt,
        elapsed: engine.elapsed,
        distanceKm: engine.distanceKm,
        pointCount: engine.points.length,
        recovered: true,
      );
    } catch (_) {
      _clearDraft();
      return const WalkTrackerState(draftLost: true);
    }
  }

  void _listenPositions() {
    _positions?.cancel();
    _positions = _location.watchPositions().listen(
      (point) {
        final engine = _engine;
        if (engine == null) return;
        if (engine.addPoint(point)) {
          _persistDraft();
          _emit();
        }
      },
      onError: (_) {},
    );
  }

  void _startTimers() {
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => _emit());
    _persistTimer?.cancel();
    _persistTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _persistDraft();
    });
  }

  void _stopTimers() {
    _tick?.cancel();
    _tick = null;
    _persistTimer?.cancel();
    _persistTimer = null;
  }

  void _emit({bool? recovered}) {
    final engine = _engine;
    if (engine == null) {
      state = const WalkTrackerState();
      return;
    }
    final now = DateTime.now();
    state = WalkTrackerState(
      phase: engine.paused ? WalkPhase.paused : WalkPhase.running,
      startedAt: engine.startedAt,
      elapsed: engine.elapsedAt(now),
      distanceKm: engine.distanceKm,
      pointCount: engine.points.length,
      recovered: recovered ?? state.recovered,
    );
  }

  void _persistDraft() {
    final engine = _engine;
    if (engine == null) return;
    try {
      _settings.put(
        HiveService.walkDraftKey,
        jsonEncode({
          'savedAt': DateTime.now().millisecondsSinceEpoch,
          'engine': engine.toJson(),
        }),
      );
    } catch (_) {}
  }

  void _clearDraft() {
    try {
      _settings.delete(HiveService.walkDraftKey);
    } catch (_) {}
  }

  void _clearSession() {
    _positions?.cancel();
    _positions = null;
    _stopTimers();
    _engine = null;
    _clearDraft();
    state = const WalkTrackerState();
  }

  void _tearDown() {
    _positions?.cancel();
    _positions = null;
    _stopTimers();
  }
}

final walkTrackerProvider =
    NotifierProvider<WalkTrackerNotifier, WalkTrackerState>(
      WalkTrackerNotifier.new,
    );
