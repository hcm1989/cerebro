import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/family_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../services/auth_service.dart';
import '../services/family_service.dart';
import '../widgets/large_action_button.dart';

class JoinFamilyScreen extends ConsumerStatefulWidget {
  const JoinFamilyScreen({super.key});

  @override
  ConsumerState<JoinFamilyScreen> createState() => _JoinFamilyScreenState();
}

class _JoinFamilyScreenState extends ConsumerState<JoinFamilyScreen> {
  static const _labelStyle = TextStyle(fontSize: 18);

  final _codeController = TextEditingController();

  bool _busy = false;

  @override
  void dispose() {
    _codeController.dispose();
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
    if (error is FamilyInviteException) {
      return l10n.errorInvite;
    }
    if (error is FamilyNotSignedInException) {
      return l10n.errorFamilySignIn;
    }
    if (error is FamilyAlreadyExistsException) {
      return l10n.errorAlreadyInFamily;
    }
    return l10n.errorInvite;
  }

  Future<void> _submit() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final code = _codeController.text;
    if (!FamilyService.isValidInviteCode(code)) {
      _showError(l10n.errorInvite);
      return;
    }

    setState(() => _busy = true);
    try {
      await ref.read(familyProvider.notifier).joinWithCode(code);
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/family');
      }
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
    final user = ref.watch(authSessionProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.joinFamily)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (user == null) ...[
              Text(l10n.errorFamilySignIn, style: _labelStyle),
              const SizedBox(height: 32),
              LargeActionButton(
                icon: Icons.login,
                label: l10n.signIn,
                onPressed: _busy ? null : () => context.push('/sign-in'),
              ),
            ] else ...[
              Text(l10n.inviteCode, style: _labelStyle),
              const SizedBox(height: 8),
              TextField(
                controller: _codeController,
                style: _labelStyle,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.done,
                autocorrect: false,
                enableSuggestions: false,
                maxLength: 8,
                enabled: !_busy,
                onSubmitted: (_) => _submit(),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                  LengthLimitingTextInputFormatter(8),
                ],
                decoration: InputDecoration(
                  hintText: l10n.inviteCode,
                  labelStyle: _labelStyle,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 18,
                  ),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 32),
              LargeActionButton(
                icon: Icons.group_add,
                label: l10n.joinFamily,
                onPressed: _busy ? null : _submit,
              ),
              const SizedBox(height: 10),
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
                            context.go('/family');
                          }
                        },
                  child: Text(l10n.cancel),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
