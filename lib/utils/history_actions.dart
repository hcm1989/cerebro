import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../models/note.dart';
import '../models/timeline_entry.dart';
import '../providers/diaper_provider.dart';
import '../providers/feeding_provider.dart';
import '../providers/formula_stock_provider.dart';
import '../providers/inventory_provider.dart';
import '../providers/medication_provider.dart';
import '../providers/mother_sleep_provider.dart';
import '../providers/mother_walk_provider.dart';
import '../providers/note_provider.dart';
import '../providers/sleep_provider.dart';
import '../providers/solid_food_provider.dart';
import '../providers/symptom_provider.dart';
import '../providers/sync_status_provider.dart';
import '../providers/water_provider.dart';
import '../providers/weight_provider.dart';

Future<bool> confirmApagarRecord(
  BuildContext context, {
  required double tapSize,
}) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(l10n.confirmApagarRecord),
        actions: [
          SizedBox(
            height: tapSize,
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
          ),
          SizedBox(
            height: tapSize,
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              child: Text(l10n.apagar),
            ),
          ),
        ],
      );
    },
  );
  return confirmed == true;
}

void deleteTimelineEntry(WidgetRef ref, TimelineEntry entry) {
  switch (entry) {
    case FeedingTimelineEntry(:final feeding):
      ref.read(feedingListProvider.notifier).remove(feeding.id);
      ref.read(formulaStockProvider.notifier).restore(feeding.formulaMl);
    case SleepTimelineEntry(:final session):
      ref.read(sleepListProvider.notifier).remove(session.id);
    case DiaperTimelineEntry(:final diaper):
      ref.read(diaperListProvider.notifier).remove(diaper.id);
      ref
          .read(inventoryListProvider.notifier)
          .restoreDiaperChange(wipesUsed: diaper.wipesUsed);
    case WeightTimelineEntry(:final entry):
      ref.read(weightListProvider.notifier).remove(entry.id);
    case WaterTimelineEntry(:final entry):
      ref.read(waterListProvider.notifier).remove(entry.id);
    case SymptomTimelineEntry(:final symptom):
      ref.read(symptomListProvider.notifier).remove(symptom.id);
    case MedicationTimelineEntry(:final medication):
      ref.read(medicationListProvider.notifier).remove(medication.id);
    case MotherWalkTimelineEntry(:final walk):
      ref.read(motherWalkListProvider.notifier).remove(walk.id);
    case MotherSleepTimelineEntry(:final session):
      ref.read(motherSleepListProvider.notifier).remove(session.id);
    case SolidFoodTimelineEntry(:final food):
      ref.read(solidFoodListProvider.notifier).remove(food.id);
  }
  unawaited(ref.read(syncServiceProvider).syncNow());
}

void restoreTimelineEntry(WidgetRef ref, TimelineEntry entry) {
  switch (entry) {
    case FeedingTimelineEntry(:final feeding):
      ref.read(feedingListProvider.notifier).add(feeding);
      ref.read(formulaStockProvider.notifier).consume(feeding.formulaMl);
    case SleepTimelineEntry(:final session):
      ref.read(sleepListProvider.notifier).add(session);
    case DiaperTimelineEntry(:final diaper):
      ref.read(diaperListProvider.notifier).add(diaper);
      ref
          .read(inventoryListProvider.notifier)
          .consumeDiaperChange(wipesUsed: diaper.wipesUsed);
    case WeightTimelineEntry(:final entry):
      ref.read(weightListProvider.notifier).add(entry);
    case WaterTimelineEntry(:final entry):
      ref.read(waterListProvider.notifier).add(entry);
    case SymptomTimelineEntry(:final symptom):
      ref.read(symptomListProvider.notifier).add(symptom);
    case MedicationTimelineEntry(:final medication):
      ref.read(medicationListProvider.notifier).add(medication);
    case MotherWalkTimelineEntry(:final walk):
      ref.read(motherWalkListProvider.notifier).add(walk);
    case MotherSleepTimelineEntry(:final session):
      ref.read(motherSleepListProvider.notifier).add(session);
    case SolidFoodTimelineEntry(:final food):
      ref.read(solidFoodListProvider.notifier).add(food);
  }
  unawaited(ref.read(syncServiceProvider).syncNow());
}

void deleteNoteRecord(WidgetRef ref, Note note) {
  ref.read(noteListProvider.notifier).remove(note.id);
  unawaited(ref.read(syncServiceProvider).syncNow());
}

void restoreNoteRecord(WidgetRef ref, Note note) {
  ref.read(noteListProvider.notifier).add(note);
  unawaited(ref.read(syncServiceProvider).syncNow());
}

void showRecordDeletedSnackBar(
  BuildContext context, {
  required VoidCallback onUndo,
}) {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  messenger.clearSnackBars();
  const duration = Duration(seconds: 3);
  final controller = messenger.showSnackBar(
    SnackBar(
      content: Text(l10n.recordDeleted),
      action: SnackBarAction(label: l10n.undo, onPressed: onUndo),
      duration: duration,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.only(left: 16, right: 16, bottom: 72),
    ),
  );
  // Night mode sets MediaQuery.disableAnimations, which can skip the
  // SnackBar timeout ticker. Close this bar explicitly after 3s.
  unawaited(
    Future<void>.delayed(duration, () {
      try {
        controller.close();
      } catch (_) {}
    }),
  );
}
