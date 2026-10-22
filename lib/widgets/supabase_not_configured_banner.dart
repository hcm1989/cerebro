import 'package:flutter/material.dart';

import '../config/supabase_env.dart';
import '../l10n/app_localizations.dart';

/// Visible only when URL + anon key are missing (dart-define or gitignored local).
class SupabaseNotConfiguredBanner extends StatelessWidget {
  const SupabaseNotConfiguredBanner({super.key});

  @override
  Widget build(BuildContext context) {
    if (isSupabaseConfigured) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            l10n.errorNotConfigured,
            style: TextStyle(fontSize: 18, color: scheme.onErrorContainer),
          ),
        ),
      ),
    );
  }
}
