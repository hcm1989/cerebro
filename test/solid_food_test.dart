import 'dart:io';

import 'package:cerebro/models/baby_profile.dart';
import 'package:cerebro/models/feeding.dart';
import 'package:cerebro/models/solid_food.dart';
import 'package:cerebro/models/timeline_entry.dart';
import 'package:cerebro/providers/daily_summary_provider.dart';
import 'package:cerebro/providers/solid_food_provider.dart';
import 'package:cerebro/services/hive_boxes.dart';
import 'package:cerebro/services/hive_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  test('solid food stays out of the feeding count', () {
    final day = DateTime(2026, 6, 1, 12);
    final summary = summarizeDay(
      day: day,
      feedings: [
        Feeding(
          id: 'b',
          kind: FeedingKind.breast,
          side: BreastSide.left,
          durationSeconds: 600,
          at: day,
        ),
      ],
      sleeps: const [],
      diapers: const [],
      weights: const [],
      waters: const [],
      solids: [
        SolidFood(
          id: 's1',
          food: 'Cenoura',
          group: SolidFoodGroup.vegetable,
          texture: SolidTexture.puree,
          reaction: SolidReaction.accepted,
          at: day,
        ),
        SolidFood(
          id: 's2',
          food: 'Pera',
          group: SolidFoodGroup.fruit,
          texture: SolidTexture.pieces,
          reaction: SolidReaction.refused,
          at: DateTime(2026, 6, 2, 9),
        ),
      ],
    );
    expect(summary.feedingCount, 1);
    expect(summary.solidCount, 1);
    expect(summary.breastCount, 1);
    expect(summary.bottleCount, 0);
  });

  test('timeline lists the solid on that day only', () {
    final day = DateTime(2026, 6, 1);
    final entries = timelineForLocalDay(
      day,
      solids: [
        SolidFood(
          id: 's1',
          food: 'Arroz',
          group: SolidFoodGroup.cereal,
          texture: SolidTexture.thicker,
          reaction: SolidReaction.reaction,
          at: DateTime(2026, 6, 1, 13),
        ),
      ],
    );
    final solids = entries.whereType<SolidFoodTimelineEntry>();
    expect(solids, hasLength(1));
    expect(solids.single.food.food, 'Arroz');
  });

  test('adapter round-trip keeps amount, reaction, and baby', () async {
    final temp = await Directory.systemTemp.createTemp('cerebro_solids_');
    addTearDown(() async {
      await Hive.close();
      if (await temp.exists()) {
        await temp.delete(recursive: true);
      }
    });
    await HiveService.initForTest(temp.path);
    final original = SolidFood(
      id: 'one',
      food: 'Ovo',
      group: SolidFoodGroup.protein,
      texture: SolidTexture.pieces,
      amount: 2,
      amountUnit: SolidAmountUnit.spoons,
      reaction: SolidReaction.reaction,
      notes: 'pele vermelha',
      at: DateTime(2026, 6, 1, 12, 30),
      babyId: 'baby-a',
    );
    await HiveBoxes.solidFoods.put(original.id, original);
    final read = HiveBoxes.solidFoods.get(original.id);
    expect(read, original);
  });

  test('list is scoped to the active baby', () async {
    final temp = await Directory.systemTemp.createTemp('cerebro_solids_scope_');
    addTearDown(() async {
      await Hive.close();
      if (await temp.exists()) {
        await temp.delete(recursive: true);
      }
    });
    await HiveService.initForTest(temp.path);
    await HiveBoxes.babyProfiles.put(
      'baby-a',
      BabyProfile(id: 'baby-a', name: 'A', birthDate: DateTime(2026, 1, 1)),
    );
    await HiveBoxes.settings.put(HiveService.activeBabyIdKey, 'baby-a');
    HiveBoxes.solidFoods.put(
      'a',
      SolidFood(
        id: 'a',
        food: 'Cenoura',
        group: SolidFoodGroup.vegetable,
        texture: SolidTexture.puree,
        reaction: SolidReaction.accepted,
        at: DateTime(2026, 6, 1, 12),
        babyId: 'baby-a',
      ),
    );
    HiveBoxes.solidFoods.put(
      'b',
      SolidFood(
        id: 'b',
        food: 'Pera',
        group: SolidFoodGroup.fruit,
        texture: SolidTexture.puree,
        reaction: SolidReaction.accepted,
        at: DateTime(2026, 6, 1, 13),
        babyId: 'baby-b',
      ),
    );

    final container = ProviderContainer();
    addTearDown(container.dispose);
    final foods = container.read(solidFoodListProvider);
    expect(foods, hasLength(1));
    expect(foods.single.food, 'Cenoura');
    expect(foods.single.babyId, 'baby-a');
  });
}
