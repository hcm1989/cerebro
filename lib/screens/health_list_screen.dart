import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/medication.dart';
import '../models/symptom.dart';
import '../models/timeline_entry.dart';
import '../providers/medication_provider.dart';
import '../providers/symptom_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../utils/date_utils.dart';
import '../widgets/empty_state.dart';
import '../widgets/inventory_stock_row.dart';
import '../widgets/large_action_button.dart';

class _SelectedHealthDayNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => startOfLocalDay(DateTime.now());

  void previous() {
    state = startOfLocalDay(state.subtract(const Duration(days: 1)));
  }

  void next() {
    final candidate = startOfLocalDay(state.add(const Duration(days: 1)));
    if (candidate.isAfter(startOfLocalDay(DateTime.now()))) return;
    state = candidate;
  }
}

final _selectedHealthDayProvider =
    NotifierProvider<_SelectedHealthDayNotifier, DateTime>(
      _SelectedHealthDayNotifier.new,
    );

class HealthListScreen extends ConsumerWidget {
  const HealthListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final day = ref.watch(_selectedHealthDayProvider);
    final entries = timelineForLocalDay(
      day,
      symptoms: ref.watch(symptomListProvider),
      medications: ref.watch(medicationListProvider),
    );
    final night = ref.watch(themeSettingsProvider).nightMode;
    final minTileHeight = night ? 64.0 : 56.0;
    final tapSize = night ? 64.0 : 56.0;
    final today = startOfLocalDay(DateTime.now());
    final isToday = isSameLocalDay(day, today);
    final dateLabel = DateFormat.yMMMd(locale).format(day);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.health)),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: InventoryStockRow(),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                IconButton(
                  style: IconButton.styleFrom(
                    minimumSize: Size(tapSize, tapSize),
                  ),
                  onPressed: () =>
                      ref.read(_selectedHealthDayProvider.notifier).previous(),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    isToday ? '${l10n.today} · $dateLabel' : dateLabel,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  style: IconButton.styleFrom(
                    minimumSize: Size(tapSize, tapSize),
                  ),
                  onPressed: isToday
                      ? null
                      : () =>
                            ref.read(_selectedHealthDayProvider.notifier).next(),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
          Expanded(
            child: entries.isEmpty
                ? EmptyState(
                    icon: Icons.health_and_safety_outlined,
                    message: l10n.emptyHealthHint,
                  )
                : ListView.separated(
                    itemCount: entries.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      return _HealthTile(
                        entry: entries[index],
                        minTileHeight: minTileHeight,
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
                    icon: Icons.thermostat,
                    label: l10n.addSymptom,
                    onPressed: () => context.push('/symptom'),
                  ),
                  const SizedBox(height: 10),
                  LargeActionButton(
                    icon: Icons.medication,
                    label: l10n.addMedication,
                    onPressed: () => context.push('/medication'),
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

class _HealthTile extends StatelessWidget {
  const _HealthTile({required this.entry, required this.minTileHeight});

  final TimelineEntry entry;
  final double minTileHeight;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final visual = _visualFor(l10n, entry);
    return ListTile(
      minTileHeight: minTileHeight,
      onTap: () => context.push(_editPathFor(entry)),
      leading: Icon(visual.icon, color: visual.color),
      title: Text(visual.label),
      subtitle: Text(visual.value),
      trailing: Text(DateFormat.Hm(locale).format(entry.at)),
    );
  }
}

class _TileVisual {
  const _TileVisual({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
}

String _editPathFor(TimelineEntry entry) {
  return switch (entry) {
    SymptomTimelineEntry(:final symptom) => '/symptom?id=${symptom.id}',
    MedicationTimelineEntry(:final medication) =>
      '/medication?id=${medication.id}',
    _ => '/',
  };
}

_TileVisual _visualFor(AppLocalizations l10n, TimelineEntry entry) {
  return switch (entry) {
    SymptomTimelineEntry(:final symptom) => _TileVisual(
      icon: Icons.thermostat,
      label: l10n.symptom,
      value: _symptomValue(l10n, symptom),
      color: const Color(0xFFE57373),
    ),
    MedicationTimelineEntry(:final medication) => _TileVisual(
      icon: Icons.medication,
      label: l10n.medication,
      value: _medicationValue(l10n, medication),
      color: const Color(0xFF7E57C2),
    ),
    _ => const _TileVisual(
      icon: Icons.help_outline,
      label: '',
      value: '',
      color: Colors.grey,
    ),
  };
}

String _symptomValue(AppLocalizations l10n, Symptom symptom) {
  final kind = switch (symptom.kind) {
    SymptomKind.fever => l10n.fever,
    SymptomKind.colic => l10n.colic,
    SymptomKind.other => l10n.otherSymptom,
  };
  final temperatureC = symptom.temperatureC;
  if (temperatureC == null) return kind;
  return '$kind · ${_decimalText(temperatureC)} °C';
}

String _medicationValue(AppLocalizations l10n, Medication medication) {
  final unit = switch (medication.unit) {
    DoseUnit.ml => l10n.unitMl,
    DoseUnit.mg => l10n.unitMg,
    DoseUnit.drops => l10n.unitDrops,
  };
  return '${medication.name} · ${_decimalText(medication.dose)} $unit';
}

String _decimalText(double value) {
  if (value == value.roundToDouble()) {
    return value.toInt().toString();
  }
  return value.toString();
}
