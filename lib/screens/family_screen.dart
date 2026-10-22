import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' hide Family;
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/family.dart';
import '../providers/auth_provider.dart';
import '../providers/family_provider.dart';
import '../providers/sync_status_provider.dart';
import '../services/auth_service.dart';
import '../services/family_service.dart';
import '../widgets/compact_ui.dart';

class FamilyScreen extends ConsumerStatefulWidget {
  const FamilyScreen({super.key});

  @override
  ConsumerState<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends ConsumerState<FamilyScreen> {
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(familyProvider.notifier).refresh();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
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
    if (error is FamilyPermissionException) {
      return l10n.errorFamilyPermission;
    }
    if (error is FamilyAlreadyExistsException) {
      return l10n.errorAlreadyInFamily;
    }
    if (error is FamilyNotSignedInException) {
      return l10n.errorFamilyCreateSignIn;
    }
    return FamilyService.userFacingMessage(error);
  }

  /// Criar. Was `_create` assigned as `onPrimary: _busy ? null : _create`.
  /// When `_busy` was true, [FilledButton.onPressed] was **null**, so the tap
  /// did nothing. A hung `loadCurrentFamily` / insert left `_busy` true with
  /// no SnackBar; a racing family refresh could also wipe a newly created
  /// family, leaving an empty screen.
  Future<void> onCreatePressed() async {
    debugPrint('FamilyScreen.onCreatePressed tap busy=$_busy');
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final user = ref.read(authSessionProvider);
    if (user == null) {
      debugPrint('FamilyScreen.onCreatePressed not signed in → /sign-in');
      _showMessage(l10n.errorFamilyCreateSignIn);
      if (!mounted) return;
      context.push('/sign-in');
      return;
    }
    setState(() => _busy = true);
    try {
      final name = _nameController.text.trim();
      await ref.read(familyProvider.notifier).createFamily(
        name: name.isEmpty ? null : name,
      );
      debugPrint(
        'FamilyScreen.onCreatePressed ok familyId='
        '${ref.read(familyProvider).family?.id}',
      );
      await ref.read(syncServiceProvider).syncNow();
    } catch (error, stack) {
      debugPrint('FamilyScreen.onCreatePressed exception: $error\n$stack');
      if (!mounted) return;
      _showMessage(_errorMessage(l10n, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> onJoinPressed() async {
    debugPrint('FamilyScreen.onJoinPressed tap busy=$_busy');
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final user = ref.read(authSessionProvider);
    if (user == null) {
      debugPrint('FamilyScreen.onJoinPressed not signed in → /sign-in');
      _showMessage(l10n.errorFamilyJoinSignIn);
      if (!mounted) return;
      context.push('/sign-in');
      return;
    }
    final code = _codeController.text;
    if (!FamilyService.isValidInviteCode(code)) {
      _showMessage(l10n.errorInvite);
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(familyProvider.notifier).joinWithCode(code);
      debugPrint(
        'FamilyScreen.onJoinPressed ok familyId='
        '${ref.read(familyProvider).family?.id}',
      );
    } catch (error, stack) {
      debugPrint('FamilyScreen.onJoinPressed exception: $error\n$stack');
      if (!mounted) return;
      _showMessage(_errorMessage(l10n, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _copyCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    _showMessage(AppLocalizations.of(context).codeCopied);
  }

  Future<void> _leaveFamily() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(familyProvider.notifier).leaveFamily();
    } catch (error, stack) {
      debugPrint('FamilyScreen.leaveFamily exception: $error\n$stack');
      if (!mounted) return;
      _showMessage(
        _errorMessage(AppLocalizations.of(context), error),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove(FamilyMember member) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.removeMember),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.removeMember),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;
    setState(() => _busy = true);
    try {
      await ref.read(familyProvider.notifier).removeMember(member.userId);
    } catch (error, stack) {
      debugPrint('FamilyScreen.removeMember exception: $error\n$stack');
      if (!mounted) return;
      _showMessage(_errorMessage(l10n, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authSessionProvider);
    final snapshot = ref.watch(familyProvider);
    final family = snapshot.family;

    return CompactPageScaffold(
      title: l10n.family,
      children: [
        if (family == null) ...[
          Text(
            l10n.familyHint,
            style: const TextStyle(fontSize: 15, letterSpacing: 0.15),
          ),
          const SizedBox(height: 12),
          CompactField(
            controller: _nameController,
            hint: l10n.familyNameHint,
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: FilledButton(
              onPressed: onCreatePressed,
              child: _busy
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    )
                  : Text(l10n.createFamilyShort),
            ),
          ),
          const SizedBox(height: 16),
          CompactField(
            controller: _codeController,
            hint: l10n.inviteCode,
            keyboardType: TextInputType.text,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
              LengthLimitingTextInputFormatter(8),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: onJoinPressed,
              child: Text(l10n.confirm),
            ),
          ),
        ] else ...[
          CompactEntryRow(
            icon: Icons.vpn_key_outlined,
            title: family.inviteCode,
            subtitle: l10n.inviteCode,
            trailing: IconButton(
              tooltip: l10n.copyCode,
              visualDensity: VisualDensity.compact,
              onPressed: _busy ? null : () => _copyCode(family.inviteCode),
              icon: const Icon(Icons.copy, size: 20),
            ),
          ),
          const SizedBox(height: 8),
          for (final member in snapshot.members)
            CompactEntryRow(
              icon: member.isOwner ? Icons.star_outline : Icons.person_outline,
              title: member.displayName.isEmpty
                  ? member.userId
                  : member.displayName,
              subtitle: [
                member.isOwner ? l10n.owner : l10n.familyMember,
                if (user?.id == member.userId) l10n.youLabel,
              ].join(' · '),
              onDelete: user != null &&
                      FamilyService.canRemoveMember(
                        actorUserId: user.id,
                        ownerUserId: family.ownerUserId,
                        targetUserId: member.userId,
                      )
                  ? () => _remove(member)
                  : null,
            ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: _busy ? null : _leaveFamily,
              child: Text(l10n.leaveFamily),
            ),
          ),
        ],
      ],
    );
  }
}
