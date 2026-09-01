import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../providers/theme_settings_provider.dart';
import '../widgets/large_action_button.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final night = ref.watch(themeSettingsProvider).nightMode;
    final secondaryHeight = night ? 64.0 : 56.0;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  'assets/logo/cerebro_icon.png',
                  width: 96,
                  height: 96,
                  filterQuality: FilterQuality.medium,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.welcomeTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.welcomeSubtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 32),
            LargeActionButton(
              icon: Icons.login,
              label: l10n.signIn,
              onPressed: () => context.push('/sign-in'),
            ),
            const SizedBox(height: 10),
            LargeActionButton(
              icon: Icons.person_add,
              label: l10n.createAccount,
              onPressed: () => context.push('/sign-up'),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: secondaryHeight,
              child: OutlinedButton(
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/');
                  }
                },
                child: Text(l10n.continueLocal),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
