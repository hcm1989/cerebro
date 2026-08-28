import 'dart:io';

import 'package:cerebro/models/mother_meal.dart';
import 'package:cerebro/models/mother_water.dart';
import 'package:cerebro/models/water_entry.dart';
import 'package:cerebro/providers/mother_meal_provider.dart';
import 'package:cerebro/providers/mother_water_provider.dart';
import 'package:cerebro/providers/water_provider.dart';
import 'package:cerebro/services/hive_boxes.dart';
import 'package:cerebro/services/hive_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory tempDir;
  late ProviderContainer container;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('cerebro_');
    await HiveService.initForTest(tempDir.path);
    container = ProviderContainer();
  });

  tearDown(() async {
    container.dispose();
    await Hive.close();
    try {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    } on FileSystemException {
      // Windows can keep a handle open briefly after Hive.close.
    }
  });

  test('MotherMeal and MotherWater adapter typeIds; WaterEntry stays 4', () {
    expect(MotherMealAdapter().typeId, 13);
    expect(MotherWaterAdapter().typeId, 14);
    expect(WaterEntryAdapter().typeId, 4);
  });

  test('two meals today kcal totals', () {
    final now = DateTime.now();
    final todayMorning = DateTime(now.year, now.month, now.day, 8);
    final todayNoon = DateTime(now.year, now.month, now.day, 13);
    final yesterday = todayMorning.subtract(const Duration(days: 1));

    final notifier = container.read(motherMealListProvider.notifier);
    notifier.add(
      MotherMeal(
        id: 'meal-1',
        at: todayMorning,
        description: 'Oats',
        kcal: 320,
        mealType: MealType.breakfast,
      ),
    );
    notifier.add(
      MotherMeal(
        id: 'meal-2',
        at: todayNoon,
        description: 'Soup',
        kcal: 480,
        mealType: MealType.lunch,
      ),
    );
    notifier.add(
      MotherMeal(
        id: 'meal-yesterday',
        at: yesterday,
        description: 'Pasta',
        kcal: 900,
        mealType: MealType.dinner,
      ),
    );
    notifier.add(
      MotherMeal(
        id: 'meal-no-kcal',
        at: todayNoon.add(const Duration(hours: 4)),
        description: 'Tea',
        mealType: MealType.snack,
      ),
    );

    final meals = HiveBoxes.motherMeals.values.toList();
    expect(motherKcalOnLocalDay(meals, now), 800);
    expect(motherMealsOnLocalDay(meals, now), hasLength(3));
    expect(HiveBoxes.motherMeals.length, 4);
    expect(HiveBoxes.motherMeals.get('meal-no-kcal')!.kcal, isNull);
  });

  test('water ml today is isolated from baby WaterEntry', () {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 10);
    final yesterday = today.subtract(const Duration(days: 1));

    container.read(waterListProvider.notifier).add(
      WaterEntry(id: 'baby-w', ml: 150, at: today),
    );
    final notifier = container.read(motherWaterListProvider.notifier);
    notifier.add(MotherWater(id: 'mom-w1', ml: 250, at: today));
    notifier.add(MotherWater(id: 'mom-w2', ml: 500, at: today));
    notifier.add(MotherWater(id: 'mom-old', ml: 200, at: yesterday));

    final mother = HiveBoxes.motherWaters.values.toList();
    expect(motherWaterMlOnLocalDay(mother, now), 750);
    expect(motherWatersOnLocalDay(mother, now), hasLength(2));
    expect(HiveBoxes.waters.length, 1);
    expect(HiveBoxes.waters.get('baby-w')!.ml, 150);
    expect(HiveBoxes.motherWaters.length, 3);
    expect(Hive.isBoxOpen(HiveService.watersBox), isTrue);
    expect(Hive.isBoxOpen(HiveService.motherWatersBox), isTrue);
    expect(Hive.isBoxOpen(HiveService.motherMealsBox), isTrue);
  });

  test('MotherMeal update keeps id and overwrites kcal and at', () {
    const id = 'meal-edit';
    final originalAt = DateTime(2026, 5, 1, 8);
    final updatedAt = DateTime(2026, 5, 1, 9, 30);
    final meal = MotherMeal(
      id: id,
      at: originalAt,
      description: 'Toast',
      kcal: 200,
      mealType: MealType.breakfast,
    );

    final notifier = container.read(motherMealListProvider.notifier);
    notifier.add(meal);
    notifier.update(
      meal.copyWith(
        at: updatedAt,
        description: 'Eggs',
        kcal: 350,
        mealType: MealType.lunch,
      ),
    );

    expect(HiveBoxes.motherMeals.length, 1);
    final stored = HiveBoxes.motherMeals.get(id)!;
    expect(stored.id, id);
    expect(stored.at, updatedAt);
    expect(stored.description, 'Eggs');
    expect(stored.kcal, 350);
    expect(stored.mealType, MealType.lunch);
  });

  test('copyWith can clear MotherMeal.kcal', () {
    final meal = MotherMeal(
      id: 'clear-kcal',
      at: DateTime(2026, 5, 2, 12),
      description: 'Salad',
      kcal: 180,
      mealType: MealType.lunch,
    );
    expect(meal.copyWith(kcal: null).kcal, isNull);
  });

  test('MotherWater update keeps id; unknown id does not create a row', () {
    const id = 'mom-water-1';
    final originalAt = DateTime(2026, 5, 3, 11);
    final updatedAt = DateTime(2026, 5, 3, 12);
    final notifier = container.read(motherWaterListProvider.notifier);
    notifier.add(MotherWater(id: id, ml: 200, at: originalAt));
    notifier.update(MotherWater(id: id, ml: 500, at: updatedAt));
    notifier.update(
      MotherWater(id: 'missing-water', ml: 100, at: updatedAt),
    );
    notifier.update(MotherWater(id: '', ml: 100, at: updatedAt));

    expect(HiveBoxes.motherWaters.length, 1);
    final stored = HiveBoxes.motherWaters.get(id)!;
    expect(stored.id, id);
    expect(stored.ml, 500);
    expect(stored.at, updatedAt);
  });
}
