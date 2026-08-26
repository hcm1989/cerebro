import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/note.dart';
import '../utils/date_utils.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

class NoteListNotifier extends Notifier<List<Note>> {
  Box<Note> get _box => ref.read(noteBoxProvider);

  @override
  List<Note> build() {
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values);
  }

  void add(Note note) {
    final id = note.id.isEmpty ? _uuid.v4() : note.id;
    final value = note.copyWith(id: id, date: startOfLocalDay(note.date));
    _box.put(id, value);
  }

  void update(Note note) {
    _box.put(note.id, note.copyWith(date: startOfLocalDay(note.date)));
  }

  void remove(String id) {
    _box.delete(id);
  }

  List<Note> _sorted(Iterable<Note> values) {
    return values.toList()..sort((a, b) => b.at.compareTo(a.at));
  }
}

final noteListProvider =
    NotifierProvider<NoteListNotifier, List<Note>>(NoteListNotifier.new);
