import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/appointment.dart';
import '../services/attribution.dart';
import '../services/remote_mappers.dart';
import '../utils/baby_scope.dart';
import 'auth_provider.dart';
import 'baby_profile_provider.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

class AppointmentListNotifier extends Notifier<List<Appointment>> {
  Box<Appointment> get _box => ref.read(appointmentBoxProvider);

  @override
  List<Appointment> build() {
    final activeId = ref.watch(activeBabyIdProvider);
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values, activeId);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values, activeId);
  }

  void add(Appointment appointment) {
    final id = appointment.id.isEmpty ? _uuid.v4() : appointment.id;
    final value = appointment.copyWith(
      id: id,
      babyId: stampBabyId(appointment.babyId),
    );
    _box.put(id, value);
    Attribution.touch(
      id,
      SyncCollections.appointment,
      user: ref.read(authSessionProvider),
    );
  }

  void update(Appointment appointment) {
    if (appointment.id.isEmpty || !_box.containsKey(appointment.id)) {
      return;
    }
    _box.put(appointment.id, appointment);
    Attribution.touch(appointment.id, SyncCollections.appointment);
  }

  void remove(String id) {
    _box.delete(id);
    Attribution.markDeleted(id, SyncCollections.appointment);
  }

  List<Appointment> _sorted(Iterable<Appointment> values, String activeId) {
    final filtered = forActiveBaby(values, (e) => e.babyId, activeId);
    return filtered..sort((a, b) => a.at.compareTo(b.at));
  }
}

final appointmentListProvider =
    NotifierProvider<AppointmentListNotifier, List<Appointment>>(
      AppointmentListNotifier.new,
    );
