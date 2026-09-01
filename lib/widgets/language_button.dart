import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_locale.dart';
import '../l10n/app_localizations.dart';
import '../providers/locale_settings_provider.dart';

class LanguageButton extends ConsumerWidget {
  const LanguageButton({
    super.key,
    this.iconSize,
    this.visualDensity,
  });

  final double? iconSize;
  final VisualDensity? visualDensity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      tooltip: l10n.languageTooltip,
      iconSize: iconSize,
      visualDensity: visualDensity,
      icon: const Icon(Icons.language),
      onPressed: () => _showPicker(context, ref),
    );
  }

  Future<void> _showPicker(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final current = ref.read(localeSettingsProvider);
    final selected = await showDialog<AppLocale>(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: Text(l10n.languageTitle),
          children: [
            _LanguageOption(
              label: l10n.languageEnglish,
              selected: current == AppLocale.en,
              onTap: () => Navigator.of(context).pop(AppLocale.en),
            ),
            _LanguageOption(
              label: l10n.languagePortuguesePortugal,
              selected: current == AppLocale.ptPT,
              onTap: () => Navigator.of(context).pop(AppLocale.ptPT),
            ),
          ],
        );
      },
    );
    if (selected == null || !context.mounted) return;
    ref.read(localeSettingsProvider.notifier).setLocale(selected);
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      selected: selected,
      trailing: selected ? const Icon(Icons.check) : null,
      onTap: onTap,
    );
  }
}
