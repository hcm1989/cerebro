import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../l10n/app_localizations.dart';
import '../models/care_origin.dart';
import '../providers/creche_provider.dart';
import '../theme/app_colors.dart';
import 'compact_ui.dart';

const _uuid = Uuid();

class CrecheStamp {
  CrecheStamp({required this.requested});

  final bool requested;
  bool active = false;
  CrecheMood? mood;
  String? originId;
  String? _boundRecordId;
  final activity = TextEditingController();

  void load(WidgetRef ref, String? entryId) {
    active = requested;
    if (entryId == null || entryId.isEmpty) return;
    final found = ref.read(careOriginListProvider.notifier).byRecord(entryId);
    if (found == null) return;
    active = true;
    mood = found.mood;
    originId = found.id;
    activity.text = found.activity;
  }

  String bindId(String current) {
    if (!active) return current;
    if (current.isNotEmpty) return current;
    return _boundRecordId ??= _uuid.v4();
  }

  void persist(WidgetRef ref, String recordId, {String babyId = ''}) {
    if (recordId.isEmpty) return;
    final notifier = ref.read(careOriginListProvider.notifier);
    if (!active) {
      final existing = notifier.byRecord(recordId);
      if (existing != null) notifier.remove(existing);
      originId = null;
      return;
    }
    notifier.upsert(
      id: originId,
      recordId: recordId,
      mood: mood,
      activity: activity.text,
      babyId: babyId,
    );
  }

  void dispose() {
    activity.dispose();
  }
}

class CrecheOriginFields extends StatelessWidget {
  const CrecheOriginFields({
    super.key,
    required this.mood,
    required this.activity,
    required this.onMood,
    this.creche = true,
    this.onPlace,
  });

  final CrecheMood? mood;
  final TextEditingController activity;
  final ValueChanged<CrecheMood?> onMood;
  final bool creche;

  /// When set, Casa and Creche can be chosen. Otherwise the Creche chip stays selected.
  final ValueChanged<bool>? onPlace;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final muted = isDarkSurface(context) ? AppColors.muted : AppColors.lightMuted;
    final choosePlace = onPlace;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (choosePlace == null)
          CompactChoiceChip(
            label: l10n.creche,
            selected: true,
            onSelected: () {},
          )
        else
          CompactEqualChips(
            children: [
              CompactChoiceChip(
                label: l10n.crecheHome,
                selected: !creche,
                fillWidth: true,
                onSelected: () => choosePlace(false),
              ),
              CompactChoiceChip(
                label: l10n.creche,
                selected: creche,
                fillWidth: true,
                onSelected: () => choosePlace(true),
              ),
            ],
          ),
        if (creche) ...[
        const SizedBox(height: 12),
        Text(
          l10n.crecheMood,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
            color: muted,
          ),
        ),
        const SizedBox(height: 6),
        CompactWrapChips(
          children: [
            CompactChoiceChip(
              label: l10n.crecheMoodWell,
              selected: mood == CrecheMood.well,
              onSelected: () => onMood(mood == CrecheMood.well ? null : CrecheMood.well),
            ),
            CompactChoiceChip(
              label: l10n.crecheMoodIrritable,
              selected: mood == CrecheMood.irritable,
              onSelected: () => onMood(
                mood == CrecheMood.irritable ? null : CrecheMood.irritable,
              ),
            ),
            CompactChoiceChip(
              label: l10n.crecheMoodSleepy,
              selected: mood == CrecheMood.sleepy,
              onSelected: () =>
                  onMood(mood == CrecheMood.sleepy ? null : CrecheMood.sleepy),
            ),
          ],
        ),
        const SizedBox(height: 10),
        CompactField(
          controller: activity,
          hint: l10n.crecheActivity,
          textCapitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: 10),
        ],
        const SizedBox(height: 10),
      ],
    );
  }
}

class CrecheTag extends StatelessWidget {
  const CrecheTag({super.key});

  @override
  Widget build(BuildContext context) {
    final muted = isDarkSurface(context) ? AppColors.muted : AppColors.lightMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: muted),
      ),
      child: Text(
        AppLocalizations.of(context).creche,
        style: TextStyle(
          fontSize: 11,
          height: 1.2,
          fontWeight: FontWeight.w600,
          color: muted,
        ),
      ),
    );
  }
}
