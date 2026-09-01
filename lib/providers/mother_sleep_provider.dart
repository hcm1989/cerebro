import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/mother_sleep.dart';
import '../services/attribution.dart';
import '../services/remote_mappers.dart';
import '../utils/date_utils.dart';
import 'auth_provider.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

List<MotherSleep> motherSleepsOnLocalDay(
  Iterable<MotherSleep> sessions,
  DateTime day,
) {
  final items = [
    for (final session in sessions)
      if (isInLocalDayRange(session.startAt, day)) session,
  ];
  items.sort((a, b) => b.startAt.compareTo(a.startAt));
  return items;
}

Duration motherSleepTotalOnLocalDay(
  Iterable<MotherSleep> sessions,
  DateTime day,
) {
  var total = Duration.zero;
  for (final session in motherSleepsOnLocalDay(sessions, day)) {
    total += session.duration;
  }
  return total;
}

Duration motherSleepLastNight(Iterable<MotherSleep> sessions, DateTime now) {
  final yesterday = startOfLocalDay(now).subtract(const Duration(days: 1));
  return motherSleepTotalOnLocalDay(sessions, yesterday);
}

Duration motherSleepToday(Iterable<MotherSleep> sessions, DateTime now) {
  return motherSleepTotalOnLocalDay(sessions, now);
}

MotherSleep? inProgressMotherSleep(Iterable<MotherSleep> sessions) {
  for (final session in sessions) {
    if (session.isInProgress) return session;
  }
  return null;
}

Duration? averageMotherSleepDuration(Iterable<MotherSleep> sessions) {
  final completed = [
    for (final session in sessions)
      if (session.endAt != null) session,
  ];
  if (completed.isEmpty) return null;
  var micros = 0;
  for (final session in completed) {
    micros += session.duration.inMicroseconds;
  }
  return Duration(microseconds: micros ~/ completed.length);
}

/// Median local clock of recent starts, or null if fewer than 3 samples.
DateTime? typicalMotherBedtime(
  Iterable<MotherSleep> sessions, {
  DateTime? now,
  int minSamples = 3,
}) {
  final starts = [
    for (final session in sessions) session.startAt.toLocal(),
  ]..sort();
  if (starts.length < minSamples) return null;
  final window = starts.length > 8 ? starts.sublist(starts.length - 8) : starts;
  final minutes = [
    for (final start in window) _bedtimeMinutes(start),
  ]..sort();
  final mid = minutes.length ~/ 2;
  final median = minutes.length.isOdd
      ? minutes[mid]
      : ((minutes[mid - 1] + minutes[mid]) / 2).round();
  final clock = (now ?? DateTime.now()).toLocal();
  final normalized = median % (24 * 60);
  return DateTime(
    clock.year,
    clock.month,
    clock.day,
    normalized ~/ 60,
    normalized % 60,
  );
}

int _bedtimeMinutes(DateTime start) {
  var minutes = start.hour * 60 + start.minute;
  if (minutes < 12 * 60) minutes += 24 * 60;
  return minutes;
}

class MotherSleepListNotifier extends Notifier<List<MotherSleep>> {
  Box<MotherSleep> get _box => ref.read(motherSleepBoxProvider);

  @override
  List<MotherSleep> build() {
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values);
  }

  void add(MotherSleep session) {
    final resolved = _withResolvedEnd(session);
    if (resolved.endAt == null) {
      _closeOtherInProgress(resolved.id);
    }
    final id = resolved.id.isEmpty ? _uuid.v4() : resolved.id;
    final value = resolved.id == id ? resolved : resolved.copyWith(id: id);
    _box.put(id, value);
    Attribution.touch(
      id,
      SyncCollections.motherSleep,
      user: ref.read(authSessionProvider),
    );
  }

  void update(MotherSleep session) {
    if (session.id.isEmpty || !_box.containsKey(session.id)) {
      return;
    }
    final resolved = _withResolvedEnd(session);
    if (resolved.endAt == null) {
      _closeOtherInProgress(resolved.id);
    }
    _box.put(resolved.id, resolved);
    Attribution.touch(resolved.id, SyncCollections.motherSleep);
  }

  void remove(String id) {
    _box.delete(id);
    Attribution.markDeleted(id, SyncCollections.motherSleep);
  }

  void startNow() {
    add(MotherSleep(id: '', startAt: DateTime.now()));
  }

  void wake(MotherSleep session, {DateTime? at}) {
    if (session.id.isEmpty) return;
    update(session.copyWith(endAt: at ?? DateTime.now()));
  }

  MotherSleep _withResolvedEnd(MotherSleep session) {
    final end = session.endAt;
    if (end == null) return session;
    final resolved = resolveMotherSleepEnd(session.startAt, end);
    if (resolved == end) return session;
    return session.copyWith(endAt: resolved);
  }

  void _closeOtherInProgress(String keepId) {
    final now = DateTime.now();
    for (final existing in _box.values.toList()) {
      if (existing.endAt == null && existing.id != keepId) {
        _box.put(existing.id, existing.copyWith(endAt: now));
        Attribution.touch(existing.id, SyncCollections.motherSleep);
      }
    }
  }

  List<MotherSleep> _sorted(Iterable<MotherSleep> values) {
    return values.toList()..sort((a, b) => b.startAt.compareTo(a.startAt));
  }
}

final motherSleepListProvider =
    NotifierProvider<MotherSleepListNotifier, List<MotherSleep>>(
      MotherSleepListNotifier.new,
    );
