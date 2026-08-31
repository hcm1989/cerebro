import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/mother_meal.dart';
import '../models/mother_sleep.dart';
import '../models/mother_walk.dart';
import '../models/mother_water.dart';
import '../providers/clock_provider.dart';
import '../providers/mother_meal_provider.dart';
import '../providers/mother_sleep_provider.dart';
import '../providers/mother_walk_provider.dart';
import '../providers/mother_water_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../providers/walk_tracker_provider.dart';
import '../utils/duration_format.dart';
import '../widgets/empty_state.dart';
import '../widgets/large_action_button.dart';

const motherSleepColor = Color(0xFF9575CD);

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
    final walks = motherWalksOnLocalDay(
      ref.watch(motherWalkListProvider),
      now,
    );
    final sleeps = ref.watch(motherSleepListProvider);
    final todaySleeps = motherSleepsOnLocalDay(sleeps, now);
    final kcal = motherKcalOnLocalDay(meals, now);
    final waterMl = motherWaterMlOnLocalDay(waters, now);
    final walkKm = motherWalkKmOnLocalDay(walks, now);
    final lastNight = motherSleepLastNight(sleeps, now);
    final todaySleep = motherSleepToday(sleeps, now);
    final inProgress = inProgressMotherSleep(sleeps);
    final bedtime = typicalMotherBedtime(sleeps, now: now);
    final tracking = ref.watch(walkTrackerProvider);
    final night = ref.watch(themeSettingsProvider).nightMode;
    final minTileHeight = night ? 64.0 : 56.0;
    final chipMin = night ? 64.0 : 56.0;
    final kmText = NumberFormat('0.00', locale).format(walkKm);
    final items = <_TodayItem>[
      for (final meal in meals) _TodayItem.meal(meal),
      for (final water in waters) _TodayItem.water(water),
      for (final walk in walks) _TodayItem.walk(walk),
      for (final sleep in todaySleeps) _TodayItem.sleep(sleep),
    ]..sort((a, b) => b.at.compareTo(a.at));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.mother)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        children: [
          Card(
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
                      l10n.lastNightSleep(formatHoursMinutes(lastNight)),
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.todayMotherSleep(formatHoursMinutes(todaySleep)),
                      style: const TextStyle(fontSize: 18),
                    ),
                    if (bedtime != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        l10n.typicalBedtime(DateFormat.Hm(locale).format(bedtime)),
                        style: const TextStyle(fontSize: 18),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      l10n.dailyKcal(kcal),
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${l10n.water} · ${l10n.milliliters(waterMl)}',
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.todayWalkKm(kmText),
                      style: const TextStyle(fontSize: 18),
                    ),
                  ],
                ),
              ),
          ),
          if (inProgress != null) ...[
            const SizedBox(height: 12),
            Card(
              color: night
                  ? const Color(0xFF2A1B3D)
                  : motherSleepColor.withValues(alpha: 0.18),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.sleepingNow,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      formatHoursMinutes(inProgress.duration),
                      style: const TextStyle(fontSize: 28),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(l10n.quickAdd, style: const TextStyle(fontSize: 18)),
          ),
          const SizedBox(height: 8),
          Align(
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
          const SizedBox(height: 16),
          if (items.isEmpty && inProgress == null)
            SizedBox(
              height: 180,
              child: EmptyState(
                icon: Icons.restaurant_outlined,
                message: l10n.emptyMother,
              ),
            )
          else
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const Divider(height: 1),
              _TodayTile(
                item: items[i],
                minTileHeight: minTileHeight,
                timeLabel: DateFormat.Hm(locale).format(items[i].at),
              ),
            ],
          const SizedBox(height: 16),
          LargeActionButton(
            icon: inProgress == null ? Icons.nightlight : Icons.alarm,
            label: inProgress == null ? l10n.sleep : l10n.wakeUp,
            backgroundColor: night ? motherSleepColor : null,
            foregroundColor: night ? const Color(0xFF1A1028) : null,
            onPressed: () {
              final notifier = ref.read(motherSleepListProvider.notifier);
              if (inProgress == null) {
                notifier.startNow();
              } else {
                notifier.wake(inProgress);
              }
            },
          ),
          const SizedBox(height: 10),
          LargeActionButton(
            icon: Icons.edit_calendar,
            label: l10n.logMotherSleep,
            onPressed: () => context.push('/mother-sleep'),
          ),
          const SizedBox(height: 10),
          LargeActionButton(
            icon: Icons.directions_walk,
            label: tracking.isActive ? l10n.continueWalk : l10n.startWalk,
            onPressed: () => context.push('/mother-walk-track'),
          ),
          const SizedBox(height: 10),
          LargeActionButton(
            icon: Icons.edit_note,
            label: l10n.logWalk,
            onPressed: () => context.push('/mother-walk'),
          ),
          const SizedBox(height: 10),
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
    );
  }
}

class _TodayItem {
  _TodayItem.meal(MotherMeal meal)
      : this._(at: meal.at, meal: meal, water: null, walk: null, sleep: null);

  _TodayItem.water(MotherWater water)
      : this._(at: water.at, meal: null, water: water, walk: null, sleep: null);

  _TodayItem.walk(MotherWalk walk)
      : this._(
          at: walk.startedAt,
          meal: null,
          water: null,
          walk: walk,
          sleep: null,
        );

  _TodayItem.sleep(MotherSleep sleep)
      : this._(
          at: sleep.startAt,
          meal: null,
          water: null,
          walk: null,
          sleep: sleep,
        );

  const _TodayItem._({
    required this.at,
    required this.meal,
    required this.water,
    required this.walk,
    required this.sleep,
  });

  final DateTime at;
  final MotherMeal? meal;
  final MotherWater? water;
  final MotherWalk? walk;
  final MotherSleep? sleep;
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
    final sleep = item.sleep;
    if (sleep != null) {
      return ListTile(
        minTileHeight: minTileHeight,
        onTap: () => context.push('/mother-sleep?id=${sleep.id}'),
        leading: const Icon(Icons.nightlight, color: motherSleepColor),
        title: Text(l10n.motherSleep),
        subtitle: Text(
          sleep.isInProgress
              ? l10n.inProgressDuration(formatHoursMinutes(sleep.duration))
              : formatHoursMinutes(sleep.duration),
        ),
        trailing: Text(timeLabel),
      );
    }
    final walk = item.walk;
    if (walk != null) {
      final locale = Localizations.localeOf(context).toString();
      final kmText = NumberFormat('0.00', locale).format(walk.distanceKm);
      final source = walk.source == WalkSource.gps
          ? l10n.walkSourceGps
          : l10n.walkSourceManual;
      return ListTile(
        minTileHeight: minTileHeight,
        onTap: () => context.push('/mother-walk?id=${walk.id}'),
        leading: const Icon(Icons.directions_walk),
        title: Text(l10n.kilometers(kmText)),
        subtitle: Text('$source · ${formatHoursMinutes(walk.duration)}'),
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
