import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../config/supabase_env.dart';
import '../l10n/app_localizations.dart';
import '../providers/theme_settings_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/large_action_button.dart';
import '../widgets/lumen_surface.dart';
import '../widgets/supabase_not_configured_banner.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final night = ref.watch(themeSettingsProvider).nightMode;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final secondaryHeight = night ? 64.0 : 56.0;
    final accent = dark ? AppColors.accent : AppColors.lightNavSelected;

    return Scaffold(
      body: Stack(
        children: [
          const AmbientBloom(),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
              children: [
                Text(
                  l10n.appTitle.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 3.2,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 28),
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          accent.withValues(alpha: 0.9),
                          accent.withValues(alpha: 0.15),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: accent.withValues(alpha: dark ? 0.35 : 0.18),
                          blurRadius: 28,
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/logo/cerebro_icon.png',
                        width: 96,
                        height: 96,
                        filterQuality: FilterQuality.medium,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  l10n.welcomeTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 26,
                    height: 1.2,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.welcomeSubtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.4,
                    color: dark ? AppColors.muted : AppColors.lightMuted,
                  ),
                ),
                const SizedBox(height: 32),
                const SupabaseNotConfiguredBanner(),
                LargeActionButton(
                  icon: Icons.login,
                  label: l10n.signIn,
                  onPressed: isSupabaseConfigured
                      ? () => context.push('/sign-in')
                      : null,
                ),
                const SizedBox(height: 10),
                LargeActionButton(
                  icon: Icons.person_add,
                  label: l10n.createAccount,
                  onPressed: isSupabaseConfigured
                      ? () => context.push('/sign-up')
                      : null,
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
        ],
      ),
    );
  }
}
