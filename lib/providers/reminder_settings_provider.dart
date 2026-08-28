import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../models/feeding.dart';
import '../models/reminder_settings.dart';
import '../models/weight_entry.dart';
import '../services/hive_service.dart';
import '../utils/date_utils.dart';
import 'hive_providers.dart';

class ReminderSettingsNotifier extends Notifier<ReminderSettings> {
  Box<dynamic>? get _boxOrNull {
    if (!Hive.isBoxOpen(HiveService.settingsBox)) return null;
    return ref.read(settingsBoxProvider);
  }

  @override
  ReminderSettings build() {
    final box = _boxOrNull;
    if (box == null) return const ReminderSettings();
    return ReminderSettings(
      feedingReminderEnabled: _asBool(
        box.get(HiveService.feedingReminderEnabledKey),
        true,
      ),
      feedingReminderHours: _asDouble(
        box.get(HiveService.feedingReminderHoursKey),
        3.0,
      ),
      weighReminderEnabled: _asBool(
        box.get(HiveService.weighReminderEnabledKey),
        true,
      ),
      weighReminderDays: _asInt(box.get(HiveService.weighReminderDaysKey), 7),
      notificationsEnabled: _asBool(
        box.get(HiveService.notificationsEnabledKey),
        false,
      ),
      quietHoursStart: _asInt(box.get(HiveService.quietHoursStartKey), 22),
      quietHoursEnd: _asInt(box.get(HiveService.quietHoursEndKey), 7),
      snoozeUntil: _asDateTime(box.get(HiveService.reminderSnoozeUntilKey)),
      dismissedFeedingAtMillis: _asNullableInt(
        box.get(HiveService.dismissedFeedingAtMillisKey),
      ),
      dismissedWeightDateMillis: _asNullableInt(
        box.get(HiveService.dismissedWeightDateMillisKey),
      ),
      dismissedFeedingId: _asNullableString(
        box.get(HiveService.dismissedFeedingIdKey),
      ),
      dismissedWeightId: _asNullableString(
        box.get(HiveService.dismissedWeightIdKey),
      ),
      dismissedMedicationId: _asNullableString(
        box.get(HiveService.dismissedMedicationIdKey),
      ),
      dismissedMedicationAtMillis: _asNullableInt(
        box.get(HiveService.dismissedMedicationAtMillisKey),
      ),
    );
  }

  void setFeedingReminderEnabled(bool enabled) {
    state = state.copyWith(feedingReminderEnabled: enabled);
    _boxOrNull?.put(HiveService.feedingReminderEnabledKey, enabled);
  }

  void setFeedingReminderHours(double hours) {
    state = state.copyWith(feedingReminderHours: hours);
    _boxOrNull?.put(HiveService.feedingReminderHoursKey, hours);
  }

  void setWeighReminderEnabled(bool enabled) {
    state = state.copyWith(weighReminderEnabled: enabled);
    _boxOrNull?.put(HiveService.weighReminderEnabledKey, enabled);
  }

  void setWeighReminderDays(int days) {
    state = state.copyWith(weighReminderDays: days);
    _boxOrNull?.put(HiveService.weighReminderDaysKey, days);
  }

  void setNotificationsEnabled(bool enabled) {
    state = state.copyWith(notificationsEnabled: enabled);
    _boxOrNull?.put(HiveService.notificationsEnabledKey, enabled);
  }

  void setQuietHoursStart(int hour) {
    state = state.copyWith(quietHoursStart: hour);
    _boxOrNull?.put(HiveService.quietHoursStartKey, hour);
  }

  void setQuietHoursEnd(int hour) {
    state = state.copyWith(quietHoursEnd: hour);
    _boxOrNull?.put(HiveService.quietHoursEndKey, hour);
  }

  void snoozeThirtyMinutes() {
    final until = DateTime.now().add(const Duration(minutes: 30));
    state = state.copyWith(snoozeUntil: until);
    _boxOrNull?.put(
      HiveService.reminderSnoozeUntilKey,
      until.toIso8601String(),
    );
  }

  void dismissFeeding() {
    final last = _latestFeeding();
    if (last == null) return;
    final millis = last.at.millisecondsSinceEpoch;
    state = state.copyWith(
      dismissedFeedingAtMillis: millis,
      dismissedFeedingId: last.id,
    );
    final box = _boxOrNull;
    box?.put(HiveService.dismissedFeedingAtMillisKey, millis);
    box?.put(HiveService.dismissedFeedingIdKey, last.id);
  }

  void dismissWeigh() {
    final last = _latestBabyWeight();
    if (last == null) return;
    final millis = startOfLocalDay(last.date).millisecondsSinceEpoch;
    state = state.copyWith(
      dismissedWeightDateMillis: millis,
      dismissedWeightId: last.id,
    );
    final box = _boxOrNull;
    box?.put(HiveService.dismissedWeightDateMillisKey, millis);
    box?.put(HiveService.dismissedWeightIdKey, last.id);
  }

  void dismissMedication(String id, DateTime at) {
    final millis = at.millisecondsSinceEpoch;
    state = state.copyWith(
      dismissedMedicationId: id,
      dismissedMedicationAtMillis: millis,
    );
    final box = _boxOrNull;
    box?.put(HiveService.dismissedMedicationIdKey, id);
    box?.put(HiveService.dismissedMedicationAtMillisKey, millis);
  }

  Feeding? _latestFeeding() {
    if (!Hive.isBoxOpen(HiveService.feedingsBox)) return null;
    final values = Hive.box<Feeding>(HiveService.feedingsBox).values;
    Feeding? last;
    for (final feeding in values) {
      if (last == null || feeding.at.isAfter(last.at)) last = feeding;
    }
    return last;
  }

  WeightEntry? _latestBabyWeight() {
    if (!Hive.isBoxOpen(HiveService.weightsBox)) return null;
    final values = Hive.box<WeightEntry>(HiveService.weightsBox).values;
    WeightEntry? last;
    for (final entry in values) {
      if (entry.subject != WeightSubject.baby) continue;
      if (last == null || entry.date.isAfter(last.date)) last = entry;
    }
    return last;
  }

  bool _asBool(dynamic raw, bool fallback) {
    if (raw is bool) return raw;
    return fallback;
  }

  double _asDouble(dynamic raw, double fallback) {
    if (raw is num) return raw.toDouble();
    return fallback;
  }

  int _asInt(dynamic raw, int fallback) {
    if (raw is int) return raw;
    if (raw is double) return raw.round();
    return fallback;
  }

  int? _asNullableInt(dynamic raw) {
    if (raw is int) return raw;
    if (raw is double) return raw.round();
    return null;
  }

  String? _asNullableString(dynamic raw) {
    if (raw is String && raw.isNotEmpty) return raw;
    return null;
  }

  DateTime? _asDateTime(dynamic raw) {
    if (raw is String && raw.isNotEmpty) return DateTime.tryParse(raw);
    return null;
  }
}

final reminderSettingsProvider =
    NotifierProvider<ReminderSettingsNotifier, ReminderSettings>(
      ReminderSettingsNotifier.new,
    );
