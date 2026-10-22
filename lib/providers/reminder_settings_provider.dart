import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../models/feeding.dart';
import '../models/reminder_settings.dart';
import '../models/sleep_session.dart';
import '../models/weight_entry.dart';
import '../services/hive_service.dart';
import '../utils/baby_scope.dart';
import '../utils/date_utils.dart';
import '../utils/night_quiet_window.dart';
import 'hive_providers.dart';
import 'sleep_provider.dart';

class ReminderSettingsNotifier extends Notifier<ReminderSettings> {
  Box<dynamic>? get _boxOrNull {
    if (!Hive.isBoxOpen(HiveService.settingsBox)) return null;
    return ref.read(settingsBoxProvider);
  }

  @override
  ReminderSettings build() {
    if (Hive.isBoxOpen(HiveService.sleepsBox)) {
      ref.watch(sleepListProvider);
    }
    final box = _boxOrNull;
    if (box == null) {
      return _withLearnedWindow(const ReminderSettings());
    }
    final loaded = ReminderSettings(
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
      quietHoursMode: _asMode(box.get(HiveService.quietHoursModeKey)),
      quietHoursStartMinutes: _asInt(
        box.get(HiveService.quietHoursStartMinutesKey),
        NightQuietWindow.fallbackStartMinutes,
      ),
      quietHoursEndMinutes: _asInt(
        box.get(HiveService.quietHoursEndMinutesKey),
        NightQuietWindow.fallbackEndMinutes,
      ),
      learnedNightStartMinutes: _asNullableInt(
        box.get(HiveService.learnedNightStartMinutesKey),
      ),
      learnedNightEndMinutes: _asNullableInt(
        box.get(HiveService.learnedNightEndMinutesKey),
      ),
      suppressNightFeedingReminders: _asBool(
        box.get(HiveService.suppressNightFeedingRemindersKey),
        true,
      ),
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
      monthiversaryEnabled: _asBool(
        box.get(HiveService.monthiversaryEnabledKey),
        true,
      ),
      birthdayReminderEnabled: _asBool(
        box.get(HiveService.birthdayReminderEnabledKey),
        true,
      ),
      dismissedAnniversaryBabyId: _asNullableString(
        box.get(HiveService.dismissedAnniversaryBabyIdKey),
      ),
      dismissedAnniversaryDateMillis: _asNullableInt(
        box.get(HiveService.dismissedAnniversaryDateMillisKey),
      ),
    );
    return _withLearnedWindow(loaded);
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

  void setQuietHoursMode(QuietHoursMode mode) {
    var next = state.copyWith(quietHoursMode: mode);
    if (mode == QuietHoursMode.auto) {
      next = _withLearnedWindow(next);
    }
    state = next;
    _persistQuiet(next);
  }

  void setQuietHoursStartMinutes(int minutes) {
    final wrapped = NightQuietWindow.wrapMinutes(minutes);
    state = state.copyWith(quietHoursStartMinutes: wrapped);
    _persistQuiet(state);
  }

  void setQuietHoursEndMinutes(int minutes) {
    final wrapped = NightQuietWindow.wrapMinutes(minutes);
    state = state.copyWith(quietHoursEndMinutes: wrapped);
    _persistQuiet(state);
  }

  void setSuppressNightFeedingReminders(bool enabled) {
    state = state.copyWith(suppressNightFeedingReminders: enabled);
    _boxOrNull?.put(HiveService.suppressNightFeedingRemindersKey, enabled);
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

  void setMonthiversaryEnabled(bool enabled) {
    state = state.copyWith(monthiversaryEnabled: enabled);
    _boxOrNull?.put(HiveService.monthiversaryEnabledKey, enabled);
  }

  void setBirthdayReminderEnabled(bool enabled) {
    state = state.copyWith(birthdayReminderEnabled: enabled);
    _boxOrNull?.put(HiveService.birthdayReminderEnabledKey, enabled);
  }

  void dismissAnniversary(String babyId, DateTime day) {
    final millis = startOfLocalDay(day).millisecondsSinceEpoch;
    state = state.copyWith(
      dismissedAnniversaryBabyId: babyId,
      dismissedAnniversaryDateMillis: millis,
    );
    final box = _boxOrNull;
    box?.put(HiveService.dismissedAnniversaryBabyIdKey, babyId);
    box?.put(HiveService.dismissedAnniversaryDateMillisKey, millis);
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
    final active = readActiveBabyId();
    final values = Hive.box<Feeding>(HiveService.feedingsBox).values;
    Feeding? last;
    for (final feeding in values) {
      if (!matchesActiveBaby(feeding.babyId, active)) continue;
      if (last == null || feeding.at.isAfter(last.at)) last = feeding;
    }
    return last;
  }

  WeightEntry? _latestBabyWeight() {
    if (!Hive.isBoxOpen(HiveService.weightsBox)) return null;
    final active = readActiveBabyId();
    final values = Hive.box<WeightEntry>(HiveService.weightsBox).values;
    WeightEntry? last;
    for (final entry in values) {
      if (entry.subject != WeightSubject.baby) continue;
      if (!matchesActiveBaby(entry.babyId, active)) continue;
      if (last == null || entry.date.isAfter(last.date)) last = entry;
    }
    return last;
  }

  ReminderSettings _withLearnedWindow(ReminderSettings settings) {
    final window = NightQuietWindow.fromSleeps(_sleeps());
    final withPattern = settings.copyWith(
      learnedNightStartMinutes: window.patternStartMinutes,
      learnedNightEndMinutes: window.patternEndMinutes,
    );
    if (withPattern.quietHoursMode != QuietHoursMode.auto) {
      return withPattern;
    }
    return withPattern.copyWith(
      quietHoursStartMinutes: window.startMinutes,
      quietHoursEndMinutes: window.endMinutes,
    );
  }

  Iterable<SleepSession> _sleeps() {
    try {
      return ref.read(sleepListProvider);
    } catch (_) {
      return const [];
    }
  }

  void _persistQuiet(ReminderSettings settings) {
    final box = _boxOrNull;
    if (box == null) return;
    box.put(HiveService.quietHoursModeKey, settings.quietHoursMode.name);
    box.put(
      HiveService.quietHoursStartMinutesKey,
      settings.quietHoursStartMinutes,
    );
    box.put(
      HiveService.quietHoursEndMinutesKey,
      settings.quietHoursEndMinutes,
    );
    box.put(
      HiveService.quietHoursStartKey,
      settings.quietHoursStart,
    );
    box.put(HiveService.quietHoursEndKey, settings.quietHoursEnd);
    if (settings.learnedNightStartMinutes != null) {
      box.put(
        HiveService.learnedNightStartMinutesKey,
        settings.learnedNightStartMinutes,
      );
    }
    if (settings.learnedNightEndMinutes != null) {
      box.put(
        HiveService.learnedNightEndMinutesKey,
        settings.learnedNightEndMinutes,
      );
    }
  }

  QuietHoursMode _asMode(dynamic raw) {
    if (raw == QuietHoursMode.manual.name || raw == 'manual') {
      return QuietHoursMode.manual;
    }
    return QuietHoursMode.auto;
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
