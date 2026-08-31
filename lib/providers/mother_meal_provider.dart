import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/mother_meal.dart';
import '../services/attribution.dart';
import '../services/remote_mappers.dart';
import '../utils/date_utils.dart';
import 'auth_provider.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

int motherKcalOnLocalDay(List<MotherMeal> meals, DateTime day) {
  final localDay = startOfLocalDay(day.toLocal());
  var total = 0;
  for (final meal in meals) {
    if (isSameLocalDay(meal.at, localDay)) {
      total += meal.kcal ?? 0;
    }
  }
  return total;
}

List<MotherMeal> motherMealsOnLocalDay(List<MotherMeal> meals, DateTime day) {
  final localDay = startOfLocalDay(day.toLocal());
  return [
    for (final meal in meals)
      if (isSameLocalDay(meal.at, localDay)) meal,
  ];
}

class MotherMealListNotifier extends Notifier<List<MotherMeal>> {
  Box<MotherMeal> get _box => ref.read(motherMealBoxProvider);

  @override
  List<MotherMeal> build() {
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values);
  }

  void add(MotherMeal meal) {
    final id = meal.id.isEmpty ? _uuid.v4() : meal.id;
    final value = meal.id == id ? meal : meal.copyWith(id: id);
    _box.put(id, value);
    Attribution.touch(
      id,
      SyncCollections.motherMeal,
      user: ref.read(authSessionProvider),
    );
  }

  void update(MotherMeal meal) {
    if (meal.id.isEmpty || !_box.containsKey(meal.id)) {
      return;
    }
    _box.put(meal.id, meal);
    Attribution.touch(meal.id, SyncCollections.motherMeal);
  }

  void remove(String id) {
    _box.delete(id);
    Attribution.markDeleted(id, SyncCollections.motherMeal);
  }

  List<MotherMeal> _sorted(Iterable<MotherMeal> values) {
    return values.toList()..sort((a, b) => b.at.compareTo(a.at));
  }
}

final motherMealListProvider =
    NotifierProvider<MotherMealListNotifier, List<MotherMeal>>(
      MotherMealListNotifier.new,
    );
