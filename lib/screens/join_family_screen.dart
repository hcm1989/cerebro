import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/family_provider.dart';
import '../services/auth_service.dart';
import '../services/family_service.dart';
import '../widgets/compact_ui.dart';

class JoinFamilyScreen extends ConsumerStatefulWidget {
  const JoinFamilyScreen({super.key});

  @override
  ConsumerState<JoinFamilyScreen> createState() => _JoinFamilyScreenState();
}

class _JoinFamilyScreenState extends ConsumerState<JoinFamilyScreen> {
  final _codeController = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/family');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  String _errorMessage(AppLocalizations l10n, Object error) {
    if (error is AuthNotConfiguredException) {
      return l10n.errorNotConfigured;
    }
    if (error is FamilyInviteException) {
      return l10n.errorInvite;
    }
    if (error is FamilyAlreadyExistsException) {
      return l10n.errorAlreadyInFamily;
    }
    if (error is FamilyNotSignedInException) {
      return l10n.errorFamilyJoinSignIn;
    }
    return FamilyService.userFacingMessage(error);
  }

  Future<void> _submit() async {
    debugPrint('JoinFamilyScreen._submit tap busy=$_busy');
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final user = ref.read(authSessionProvider);
    if (user == null) {
      _showError(l10n.errorFamilyJoinSignIn);
      if (!mounted) return;
      context.push('/sign-in');
      return;
    }
    final code = _codeController.text;
    if (!FamilyService.isValidInviteCode(code)) {
      _showError(l10n.errorInvite);
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(familyProvider.notifier).joinWithCode(code);
      if (!mounted) return;
      _leave();
    } catch (error, stack) {
      debugPrint('JoinFamilyScreen._submit exception: $error\n$stack');
      if (!mounted) return;
      _showError(_errorMessage(l10n, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CompactRecordScaffold(
      title: l10n.joinFamily,
      cancelLabel: l10n.cancel,
      onCancel: _leave,
      saveLabel: l10n.confirm,
      onSave: _submit,
      children: [
        CompactField(
          controller: _codeController,
          hint: l10n.inviteCode,
          keyboardType: TextInputType.text,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
            LengthLimitingTextInputFormatter(8),
          ],
        ),
      ],
    );
  }
}
