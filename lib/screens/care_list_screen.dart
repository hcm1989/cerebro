import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../providers/appointment_provider.dart';
import '../providers/vaccine_provider.dart';
import '../utils/history_actions.dart';
import '../widgets/compact_ui.dart';
import '../widgets/empty_state.dart';

enum _CareTab { vaccines, appointments }

class CareListScreen extends ConsumerStatefulWidget {
  const CareListScreen({super.key});

  @override
  ConsumerState<CareListScreen> createState() => _CareListScreenState();
}

class _CareListScreenState extends ConsumerState<CareListScreen> {
  _CareTab _tab = _CareTab.vaccines;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final dateFormat = DateFormat.MMMd(locale);
    final vaccines = ref.watch(vaccineListProvider);
    final appointments = ref.watch(appointmentListProvider);

    return CompactPageScaffold(
      title: l10n.vaccinesAndAppointments,
      actions: [
        IconButton(
          onPressed: () => context.push(
            _tab == _CareTab.vaccines ? '/vaccine' : '/appointment',
          ),
          icon: const Icon(Icons.add),
        ),
      ],
      children: [
        CompactSegmented<_CareTab>(
          segments: [
            ButtonSegment(
              value: _CareTab.vaccines,
              label: Text(l10n.vaccines),
            ),
            ButtonSegment(
              value: _CareTab.appointments,
              label: Text(l10n.appointments),
            ),
          ],
          selected: _tab,
          onChanged: (tab) => setState(() => _tab = tab),
        ),
        const SizedBox(height: 10),
        if (_tab == _CareTab.vaccines)
          if (vaccines.isEmpty)
            SizedBox(
              height: 160,
              child: EmptyState(
                icon: Icons.vaccines_outlined,
                message: l10n.emptyCare,
              ),
            )
          else
            for (final vaccine in vaccines)
              CompactEntryRow(
                icon: Icons.vaccines_outlined,
                title: vaccine.name,
                subtitle: dateFormat.format(vaccine.scheduledDate),
                trailing: Switch(
                  value: vaccine.reminderOn,
                  onChanged: (value) {
                    ref.read(vaccineListProvider.notifier).update(
                      vaccine.copyWith(reminderOn: value),
                    );
                  },
                ),
                onEdit: () => context.push('/vaccine?id=${vaccine.id}'),
                onDelete: () async {
                  final ok = await confirmApagarRecord(context, tapSize: 48);
                  if (!ok) return;
                  ref.read(vaccineListProvider.notifier).remove(vaccine.id);
                },
              )
        else if (appointments.isEmpty)
          SizedBox(
            height: 160,
            child: EmptyState(
              icon: Icons.event_outlined,
              message: l10n.emptyCare,
            ),
          )
        else
          for (final appointment in appointments)
            CompactEntryRow(
              icon: Icons.event_outlined,
              title: appointment.title,
              subtitle: dateFormat.format(appointment.at),
              trailing: Switch(
                value: appointment.reminderOn,
                onChanged: (value) {
                  ref.read(appointmentListProvider.notifier).update(
                    appointment.copyWith(reminderOn: value),
                  );
                },
              ),
              onEdit: () =>
                  context.push('/appointment?id=${appointment.id}'),
              onDelete: () async {
                final ok = await confirmApagarRecord(context, tapSize: 48);
                if (!ok) return;
                ref
                    .read(appointmentListProvider.notifier)
                    .remove(appointment.id);
              },
            ),
      ],
    );
  }
}
