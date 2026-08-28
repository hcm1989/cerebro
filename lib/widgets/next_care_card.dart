import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../providers/appointment_provider.dart';
import '../providers/clock_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../providers/vaccine_provider.dart';
import '../utils/next_care.dart';

class NextCareCard extends ConsumerWidget {
  const NextCareCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(appClockProvider);
    final next = pickNextCare(
      vaccines: ref.watch(vaccineListProvider),
      appointments: ref.watch(appointmentListProvider),
      now: now,
    );
    if (next == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final night = ref.watch(themeSettingsProvider).nightMode;
    final tapSize = night ? 64.0 : 48.0;
    final dateLabel = next.isDateOnly
        ? DateFormat.yMMMd(locale).format(next.at)
        : '${DateFormat.yMMMd(locale).format(next.at)} · ${DateFormat.Hm(locale).format(next.at)}';

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Card(
        child: ListTile(
          minTileHeight: tapSize,
          leading: Icon(next.icon),
          title: Text(l10n.nextCare),
          subtitle: Text('${next.title} · $dateLabel'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/care'),
        ),
      ),
    );
  }
}
