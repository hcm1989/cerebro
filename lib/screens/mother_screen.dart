import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/mother_meal.dart';
import '../models/mother_water.dart';
import '../providers/clock_provider.dart';
import '../providers/mother_meal_provider.dart';
import '../providers/mother_water_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/large_action_button.dart';

class MotherScreen extends ConsumerWidget {
  const MotherScreen({super.key});

  static const _quickAmounts = [200, 250, 500];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final now = ref.watch(appClockProvider);
    final meals = motherMealsOnLocalDay(ref.watch(motherMealListProvider), now);
    final waters = motherWatersOnLocalDay(
      ref.watch(motherWaterListProvider),
      now,
    );
    final kcal = motherKcalOnLocalDay(meals, now);
    final waterMl = motherWaterMlOnLocalDay(waters, now);
    final night = ref.watch(themeSettingsProvider).nightMode;
    final minTileHeight = night ? 64.0 : 56.0;
    final chipMin = night ? 64.0 : 56.0;
    final items = <_TodayItem>[
      for (final meal in meals) _TodayItem.meal(meal),
      for (final water in waters) _TodayItem.water(water),
    ]..sort((a, b) => b.at.compareTo(a.at));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.mother)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.today,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.dailyKcal(kcal),
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${l10n.water} · ${l10n.milliliters(waterMl)}',
                      style: const TextStyle(fontSize: 18),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(l10n.quickAdd, style: const TextStyle(fontSize: 18)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final ml in _quickAmounts)
                    ConstrainedBox(
                      constraints: BoxConstraints(minHeight: chipMin),
                      child: FilterChip(
                        showCheckmark: false,
                        label: Text(
                          l10n.milliliters(ml),
                          style: const TextStyle(fontSize: 18),
                        ),
                        selected: false,
                        onSelected: (_) {
                          ref.read(motherWaterListProvider.notifier).add(
                            MotherWater(id: '', ml: ml, at: DateTime.now()),
                          );
                        },
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        labelPadding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        materialTapTargetSize: MaterialTapTargetSize.padded,
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? EmptyState(
                    icon: Icons.restaurant_outlined,
                    message: l10n.emptyMother,
                  )
                : ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      return _TodayTile(
                        item: items[index],
                        minTileHeight: minTileHeight,
                        timeLabel: DateFormat.Hm(locale).format(items[index].at),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                children: [
                  LargeActionButton(
                    icon: Icons.restaurant,
                    label: l10n.addMeal,
                    onPressed: () => context.push('/mother-meal'),
                  ),
                  const SizedBox(height: 10),
                  LargeActionButton(
                    icon: Icons.water_drop,
                    label: l10n.water,
                    onPressed: () => context.push('/mother-water'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayItem {
  _TodayItem.meal(MotherMeal meal)
      : this._(at: meal.at, meal: meal, water: null);

  _TodayItem.water(MotherWater water)
      : this._(at: water.at, meal: null, water: water);

  const _TodayItem._({
    required this.at,
    required this.meal,
    required this.water,
  });

  final DateTime at;
  final MotherMeal? meal;
  final MotherWater? water;
}

class _TodayTile extends StatelessWidget {
  const _TodayTile({
    required this.item,
    required this.minTileHeight,
    required this.timeLabel,
  });

  final _TodayItem item;
  final double minTileHeight;
  final String timeLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final meal = item.meal;
    if (meal != null) {
      final kcal = meal.kcal;
      return ListTile(
        minTileHeight: minTileHeight,
        onTap: () => context.push('/mother-meal?id=${meal.id}'),
        leading: const Icon(Icons.restaurant),
        title: Text(meal.description),
        subtitle: Text(
          kcal == null
              ? _mealTypeLabel(l10n, meal.mealType)
              : '${_mealTypeLabel(l10n, meal.mealType)} · $kcal kcal',
        ),
        trailing: Text(timeLabel),
      );
    }
    final water = item.water!;
    return ListTile(
      minTileHeight: minTileHeight,
      onTap: () => context.push('/mother-water?id=${water.id}'),
      leading: const Icon(Icons.water_drop),
      title: Text(l10n.milliliters(water.ml)),
      subtitle: Text(l10n.water),
      trailing: Text(timeLabel),
    );
  }
}

String _mealTypeLabel(AppLocalizations l10n, MealType type) {
  return switch (type) {
    MealType.breakfast => l10n.breakfast,
    MealType.lunch => l10n.lunch,
    MealType.dinner => l10n.dinner,
    MealType.snack => l10n.snack,
  };
}
