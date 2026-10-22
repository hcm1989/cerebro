import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/baby_profile.dart';
import '../providers/baby_profile_provider.dart';
import '../theme/app_colors.dart';
import '../utils/baby_scope.dart';
import 'baby_avatar.dart';
import 'compact_ui.dart';

void onHomeBabyTap(BuildContext context, WidgetRef ref) {
  final babies = ref.read(babyListProvider);
  if (babies.length >= 2) {
    showBabySwitcherSheet(context, ref);
    return;
  }
  context.push('/baby');
}

Future<void> showBabySwitcherSheet(BuildContext context, WidgetRef ref) {
  final l10n = AppLocalizations.of(context);
  final dark = isDarkSurface(context);
  final babies = ref.read(babyListProvider);
  final activeId = ref.read(activeBabyIdProvider);
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: dark ? AppColors.surface : AppColors.lightCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final baby in babies)
                _BabyTile(
                  baby: baby,
                  selected: baby.id == activeId,
                  fallback: l10n.baby,
                  onTap: () {
                    ref.read(activeBabyIdProvider.notifier).setId(baby.id);
                    Navigator.of(sheetContext).pop();
                  },
                ),
              ListTile(
                minTileHeight: 48,
                leading: Icon(
                  Icons.add,
                  color: compactAccent(sheetContext),
                ),
                title: Text(
                  l10n.addBaby,
                  style: const TextStyle(
                    fontSize: 16,
                    letterSpacing: 0.15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  context.push('/baby/edit?new=1');
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _BabyTile extends StatelessWidget {
  const _BabyTile({
    required this.baby,
    required this.selected,
    required this.fallback,
    required this.onTap,
  });

  final BabyProfile baby;
  final bool selected;
  final String fallback;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = babyFirstName(baby.name, fallback);
    return ListTile(
      minTileHeight: 48,
      leading: BabyAvatar(
        name: baby.name,
        photoPath: baby.photoPath,
        radius: 18,
      ),
      title: Text(
        name,
        style: const TextStyle(
          fontSize: 16,
          letterSpacing: 0.15,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: selected
          ? Icon(Icons.check, color: compactAccent(context))
          : null,
      onTap: onTap,
    );
  }
}
