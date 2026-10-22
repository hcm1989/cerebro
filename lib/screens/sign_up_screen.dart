import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../config/supabase_env.dart';
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/family_provider.dart';
import '../providers/sync_status_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../services/auth_service.dart';
import '../widgets/large_action_button.dart';
import '../widgets/supabase_not_configured_banner.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  static const _labelStyle = TextStyle(fontSize: 18);

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _busy = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  String _errorMessage(AppLocalizations l10n, Object error) {
    if (error is AuthNotConfiguredException) {
      return l10n.errorNotConfigured;
    }
    return l10n.errorAuth;
  }

  Future<void> _submit() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty || password.length < 6) {
      _showError(l10n.errorAuth);
      return;
    }

    setState(() => _busy = true);
    try {
      await ref
          .read(authSessionProvider.notifier)
          .signUp(email, password, _nameController.text);
      if (!mounted) return;
      await ref.read(familyProvider.notifier).refresh();
      if (!mounted) return;
      try {
        await ref.read(syncServiceProvider).syncNow();
      } catch (_) {}
      if (!mounted) return;
      context.go('/');
    } catch (error) {
      if (!mounted) return;
      _showError(_errorMessage(l10n, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final night = ref.watch(themeSettingsProvider).nightMode;
    final tapSize = night ? 64.0 : 56.0;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.createAccount)),
      body: SafeArea(
        child: AutofillGroup(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SupabaseNotConfiguredBanner(),
              Text(l10n.displayName, style: _labelStyle),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                style: _labelStyle,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                enabled: !_busy,
                decoration: InputDecoration(
                  hintText: l10n.optional,
                  labelStyle: _labelStyle,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 18,
                  ),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              Text(l10n.email, style: _labelStyle),
              const SizedBox(height: 8),
              TextField(
                controller: _emailController,
                style: _labelStyle,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                autocorrect: false,
                enabled: !_busy,
                decoration: const InputDecoration(
                  labelStyle: _labelStyle,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 18,
                  ),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              Text(l10n.password, style: _labelStyle),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController,
                style: _labelStyle,
                obscureText: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                autocorrect: false,
                enableSuggestions: false,
                enabled: !_busy,
                onSubmitted: (_) => _submit(),
                decoration: const InputDecoration(
                  labelStyle: _labelStyle,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 18,
                  ),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 32),
              LargeActionButton(
                icon: Icons.person_add,
                label: l10n.createAccount,
                onPressed: _busy || !isSupabaseConfigured ? null : _submit,
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: tapSize,
                child: TextButton(
                  onPressed: _busy || !isSupabaseConfigured
                      ? null
                      : () => context.push('/sign-in'),
                  child: Text(l10n.alreadyHaveAccount),
                ),
              ),
              SizedBox(
                width: double.infinity,
                height: tapSize,
                child: TextButton(
                  onPressed: _busy
                      ? null
                      : () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/');
                          }
                        },
                  child: Text(l10n.cancel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
