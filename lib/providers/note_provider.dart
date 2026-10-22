import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/note.dart';
import '../services/attribution.dart';
import '../services/remote_mappers.dart';
import '../utils/baby_scope.dart';
import '../utils/date_utils.dart';
import 'auth_provider.dart';
import 'baby_profile_provider.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

class NoteListNotifier extends Notifier<List<Note>> {
  Box<Note> get _box => ref.read(noteBoxProvider);

  @override
  List<Note> build() {
    final activeId = ref.watch(activeBabyIdProvider);
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values, activeId);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values, activeId);
  }

  void add(Note note) {
    final id = note.id.isEmpty ? _uuid.v4() : note.id;
    final value = note.copyWith(
      id: id,
      date: startOfLocalDay(note.date),
      babyId: stampBabyId(note.babyId),
    );
    _box.put(id, value);
    Attribution.touch(
      id,
      SyncCollections.notes,
      user: ref.read(authSessionProvider),
    );
  }

  void update(Note note) {
    _box.put(note.id, note.copyWith(date: startOfLocalDay(note.date)));
    Attribution.touch(note.id, SyncCollections.notes);
  }

  void remove(String id) {
    _box.delete(id);
    Attribution.markDeleted(id, SyncCollections.notes);
  }

  List<Note> _sorted(Iterable<Note> values, String activeId) {
    final filtered = forActiveBaby(values, (e) => e.babyId, activeId);
    return filtered..sort((a, b) => b.at.compareTo(a.at));
  }
}

final noteListProvider =
    NotifierProvider<NoteListNotifier, List<Note>>(NoteListNotifier.new);
