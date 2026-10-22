import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../providers/package_info_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../theme/app_colors.dart';

class AppVersionFooter extends ConsumerWidget {
  const AppVersionFooter({super.key, this.textAlign = TextAlign.center});

  final TextAlign textAlign;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(packageInfoProvider).valueOrNull;
    final version = info?.version.trim() ?? '';
    if (version.isEmpty) return const SizedBox.shrink();
    final build = info?.buildNumber.trim() ?? '';
    final l10n = AppLocalizations.of(context);
    final night = ref.watch(themeSettingsProvider).nightMode;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final tapSize = textAlign == TextAlign.center && night ? 64.0 : 40.0;
    final label = l10n.appVersion(version, build);
    final copyText = build.isEmpty
        ? '${l10n.appTitle} $version'
        : '${l10n.appTitle} $version ($build)';
    final color = dark
        ? AppColors.muted
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return InkWell(
      onTap: () async {
        await Clipboard.setData(ClipboardData(text: copyText));
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.codeCopied)),
        );
      },
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: tapSize, minWidth: 48),
        child: Align(
          alignment: switch (textAlign) {
            TextAlign.left || TextAlign.start => Alignment.centerLeft,
            TextAlign.right || TextAlign.end => Alignment.centerRight,
            _ => Alignment.center,
          },
          child: Text(
            label,
            textAlign: textAlign,
            style: TextStyle(
              fontSize: 13,
              letterSpacing: 0.2,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}
