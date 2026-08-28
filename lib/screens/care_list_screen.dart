import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/appointment.dart';
import '../models/vaccine.dart';
import '../providers/appointment_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../providers/vaccine_provider.dart';
import '../utils/date_utils.dart';
import '../widgets/empty_state.dart';
import '../widgets/large_action_button.dart';

class CareListScreen extends ConsumerWidget {
  const CareListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final vaccines = ref.watch(vaccineListProvider);
    final appointments = ref.watch(appointmentListProvider);
    final night = ref.watch(themeSettingsProvider).nightMode;
    final minTileHeight = night ? 64.0 : 56.0;
    final groups = _groupCare(
      vaccines: vaccines,
      appointments: appointments,
      now: DateTime.now(),
    );

    final isEmpty = groups.upcoming.isEmpty &&
        groups.overdue.isEmpty &&
        groups.past.isEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.vaccinesAndAppointments)),
      body: Column(
        children: [
          Expanded(
            child: isEmpty
                ? EmptyState(
                    icon: Icons.vaccines_outlined,
                    message: l10n.emptyCare,
                  )
                : ListView(
                    children: [
                      if (groups.upcoming.isNotEmpty)
                        _Section(
                          title: l10n.upcoming,
                          items: groups.upcoming,
                          locale: locale,
                          minTileHeight: minTileHeight,
                        ),
                      if (groups.overdue.isNotEmpty)
                        _Section(
                          title: l10n.overdueNow,
                          items: groups.overdue,
                          locale: locale,
                          minTileHeight: minTileHeight,
                        ),
                      if (groups.past.isNotEmpty)
                        _Section(
                          title: l10n.history,
                          items: groups.past,
                          locale: locale,
                          minTileHeight: minTileHeight,
                        ),
                    ],
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                children: [
                  LargeActionButton(
                    icon: Icons.vaccines,
                    label: l10n.addVaccine,
                    onPressed: () => context.push('/vaccine'),
                  ),
                  const SizedBox(height: 10),
                  LargeActionButton(
                    icon: Icons.event,
                    label: l10n.addAppointment,
                    onPressed: () => context.push('/appointment'),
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

class _CareGroups {
  const _CareGroups({
    required this.upcoming,
    required this.overdue,
    required this.past,
  });

  final List<_CareItem> upcoming;
  final List<_CareItem> overdue;
  final List<_CareItem> past;
}

class _CareItem {
  const _CareItem({
    required this.date,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.route,
  });

  final DateTime date;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String route;
}

_CareGroups _groupCare({
  required List<Vaccine> vaccines,
  required List<Appointment> appointments,
  required DateTime now,
}) {
  final today = startOfLocalDay(now);
  final upcomingEnd = today.add(const Duration(days: 90));
  final pastStart = today.subtract(const Duration(days: 90));
  final upcoming = <_CareItem>[];
  final overdue = <_CareItem>[];
  final past = <_CareItem>[];

  for (final vaccine in vaccines) {
    final scheduled = startOfLocalDay(vaccine.scheduledDate);
    if (vaccine.givenDate == null) {
      if (!scheduled.isBefore(today) && scheduled.isBefore(upcomingEnd)) {
        upcoming.add(_vaccineItem(vaccine, scheduled));
      } else if (scheduled.isBefore(today)) {
        overdue.add(_vaccineItem(vaccine, scheduled));
      }
    } else {
      final givenDay = startOfLocalDay(vaccine.givenDate!);
      if (!givenDay.isBefore(pastStart) && !givenDay.isAfter(today)) {
        past.add(_vaccineItem(vaccine, givenDay));
      }
    }
  }

  for (final appointment in appointments) {
    if (!appointment.at.isBefore(today)) {
      if (appointment.at.isBefore(upcomingEnd)) {
        upcoming.add(_appointmentItem(appointment));
      }
    } else if (!appointment.at.isBefore(pastStart)) {
      past.add(_appointmentItem(appointment));
    }
  }

  upcoming.sort((a, b) => a.date.compareTo(b.date));
  overdue.sort((a, b) => a.date.compareTo(b.date));
  past.sort((a, b) => b.date.compareTo(a.date));
  return _CareGroups(upcoming: upcoming, overdue: overdue, past: past);
}

_CareItem _vaccineItem(Vaccine vaccine, DateTime date) {
  return _CareItem(
    date: date,
    title: vaccine.name,
    subtitle: vaccine.notes,
    icon: Icons.vaccines,
    color: const Color(0xFF26A69A),
    route: '/vaccine?id=${vaccine.id}',
  );
}

_CareItem _appointmentItem(Appointment appointment) {
  return _CareItem(
    date: appointment.at,
    title: appointment.title,
    subtitle: appointment.place,
    icon: Icons.event,
    color: const Color(0xFF5C6BC0),
    route: '/appointment?id=${appointment.id}',
  );
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.items,
    required this.locale,
    required this.minTileHeight,
  });

  final String title;
  final List<_CareItem> items;
  final String locale;
  final double minTileHeight;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat.yMMMd(locale);
    final timeFormat = DateFormat.Hm(locale);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ),
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const Divider(height: 1),
          _CareTile(
            item: items[i],
            minTileHeight: minTileHeight,
            dateLabel: dateFormat.format(items[i].date),
            timeLabel: timeFormat.format(items[i].date),
          ),
        ],
      ],
    );
  }
}

class _CareTile extends StatelessWidget {
  const _CareTile({
    required this.item,
    required this.minTileHeight,
    required this.dateLabel,
    required this.timeLabel,
  });

  final _CareItem item;
  final double minTileHeight;
  final String dateLabel;
  final String timeLabel;

  @override
  Widget build(BuildContext context) {
    final subtitle = item.subtitle.trim();
    return ListTile(
      minTileHeight: minTileHeight,
      onTap: () => context.push(item.route),
      leading: Icon(item.icon, color: item.color),
      title: Text(item.title),
      subtitle: Text(
        subtitle.isEmpty ? dateLabel : '$dateLabel · $subtitle',
      ),
      trailing: Text(timeLabel),
    );
  }
}
