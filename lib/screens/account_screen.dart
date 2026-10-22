import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../config/supabase_env.dart';
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../widgets/app_version_footer.dart';
import '../widgets/compact_ui.dart';

class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  bool _busy = false;

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _signOut() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(authSessionProvider.notifier).signOut();
    } catch (_) {
      if (!mounted) return;
      _showError(AppLocalizations.of(context).errorSignOut);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authSessionProvider);

    return CompactPageScaffold(
      title: l10n.account,
      children: [
        if (user != null)
          CompactEntryRow(
            icon: Icons.email_outlined,
            title: user.email.isEmpty ? l10n.emDash : user.email,
            subtitle: l10n.email,
          )
        else
          CompactEntryRow(
            icon: Icons.email_outlined,
            title: l10n.emDash,
            subtitle: l10n.email,
          ),
        const SizedBox(height: 16),
        if (user == null)
          CompactDualButtons(
            primaryLabel: l10n.signIn,
            onPrimary: _busy || !isSupabaseConfigured
                ? null
                : () => context.push('/sign-in'),
            secondaryLabel: l10n.createAccount,
            onSecondary: _busy || !isSupabaseConfigured
                ? null
                : () => context.push('/sign-up'),
          )
        else
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: _busy ? null : _signOut,
              child: Text(l10n.signOut),
            ),
          ),
        const SizedBox(height: 24),
        const AppVersionFooter(),
      ],
    );
  }
}
