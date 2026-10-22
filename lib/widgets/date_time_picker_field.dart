import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../providers/theme_settings_provider.dart';
import '../theme/app_colors.dart';
import '../utils/date_utils.dart';
import 'compact_ui.dart';

class DateTimePickerField extends ConsumerWidget {
  const DateTimePickerField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.dateOnly = false,
    this.futureDays = 1,
    this.firstDate,
    this.compact = false,
  });

  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final bool dateOnly;
  final int futureDays;
  final DateTime? firstDate;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nightMode = ref.watch(themeSettingsProvider).nightMode;
    final minHeight = nightMode ? 64.0 : 56.0;
    final locale = Localizations.localeOf(context).toString();
    final format = compact && dateOnly
        ? DateFormat('dd/MM/yyyy')
        : dateOnly
            ? DateFormat.yMMMd(locale)
            : compact
                ? DateFormat.MMMd(locale).add_Hm()
                : DateFormat.yMMMd(locale).add_jm();
    final text = format.format(value);

    if (compact) {
      final dark = Theme.of(context).brightness == Brightness.dark;
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _pick(context),
          borderRadius: BorderRadius.circular(14),
          child: Ink(
            decoration: compactTileDecoration(context),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    Icon(
                      dateOnly ? Icons.calendar_today : Icons.schedule,
                      size: 18,
                      color: compactAccent(context),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        text,
                        style: TextStyle(
                          fontSize: 15,
                          letterSpacing: 0.15,
                          color: dark
                              ? AppColors.onSurface
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: dark
                          ? AppColors.muted
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          height: minHeight,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: Size(double.infinity, minHeight),
            ),
            onPressed: () => _pick(context),
            child: Text(
              text,
              style: const TextStyle(fontSize: 18),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pick(BuildContext context) async {
    final firstDate = this.firstDate ?? DateTime(2020);
    final lastDate = DateTime.now().add(Duration(days: futureDays));
    var initialDate = value;
    if (initialDate.isBefore(firstDate)) initialDate = firstDate;
    if (initialDate.isAfter(lastDate)) initialDate = lastDate;
    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (date == null || !context.mounted) return;

    if (dateOnly) {
      onChanged(startOfLocalDay(date));
      return;
    }

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(value),
    );
    if (time == null || !context.mounted) return;
    onChanged(combineLocalDateAndTime(date, time.hour, time.minute));
  }
}
