import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../widgets/large_action_button.dart';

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
    final night = ref.watch(themeSettingsProvider).nightMode;
    final tapSize = night ? 64.0 : 56.0;
    final user = ref.watch(authSessionProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.account)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (user == null) ...[
              Text(
                l10n.accountLocalHint,
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 32),
              LargeActionButton(
                icon: Icons.login,
                label: l10n.signIn,
                onPressed: _busy ? null : () => context.push('/sign-in'),
              ),
              const SizedBox(height: 10),
              LargeActionButton(
                icon: Icons.person_add,
                label: l10n.createAccount,
                onPressed: _busy ? null : () => context.push('/sign-up'),
              ),
            ] else ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                minTileHeight: tapSize,
                leading: const Icon(Icons.email),
                title: Text(l10n.email, style: const TextStyle(fontSize: 18)),
                subtitle: Text(
                  user.email.isEmpty ? l10n.emDash : user.email,
                  style: const TextStyle(fontSize: 18),
                ),
              ),
              if (user.displayName != null && user.displayName!.isNotEmpty)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  minTileHeight: tapSize,
                  leading: const Icon(Icons.badge),
                  title: Text(
                    l10n.displayName,
                    style: const TextStyle(fontSize: 18),
                  ),
                  subtitle: Text(
                    user.displayName ?? '',
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                minTileHeight: tapSize,
                leading: const Icon(Icons.group),
                title: Text(l10n.family, style: const TextStyle(fontSize: 18)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/family'),
              ),
              const SizedBox(height: 32),
              LargeActionButton(
                icon: Icons.logout,
                label: l10n.signOut,
                onPressed: _busy ? null : _signOut,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
