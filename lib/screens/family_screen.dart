import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' hide Family;
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/family.dart';
import '../providers/auth_provider.dart';
import '../providers/family_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../services/auth_service.dart';
import '../services/family_service.dart';
import '../widgets/large_action_button.dart';

class FamilyScreen extends ConsumerStatefulWidget {
  const FamilyScreen({super.key});

  @override
  ConsumerState<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends ConsumerState<FamilyScreen> {
  static const _labelStyle = TextStyle(fontSize: 18);

  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(familyProvider.notifier).refresh();
    });
  }

  void _showMessage(String message) {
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
    if (error is FamilyPermissionException) {
      return l10n.errorFamilyPermission;
    }
    if (error is FamilyAlreadyExistsException) {
      return l10n.errorAlreadyInFamily;
    }
    return l10n.errorFamilyUpdate;
  }

  Future<void> _create() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(familyProvider.notifier).createFamily();
    } catch (error) {
      if (!mounted) return;
      _showMessage(_errorMessage(AppLocalizations.of(context), error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _copyCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    _showMessage(AppLocalizations.of(context).codeCopied);
  }

  Future<void> _remove(FamilyMember member) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final night = ref.read(themeSettingsProvider).nightMode;
    final tapSize = night ? 64.0 : 56.0;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.removeMember),
          content: Text(
            member.displayName.isEmpty ? member.userId : member.displayName,
            style: _labelStyle,
          ),
          actions: [
            SizedBox(
              height: tapSize,
              child: TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.cancel),
              ),
            ),
            SizedBox(
              height: tapSize,
              child: TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.removeMember),
              ),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;

    setState(() => _busy = true);
    try {
      await ref.read(familyProvider.notifier).removeMember(member.userId);
    } catch (error) {
      if (!mounted) return;
      _showMessage(_errorMessage(l10n, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _roleLabel(AppLocalizations l10n, FamilyRole role) {
    if (role == FamilyRole.owner) return l10n.owner;
    return l10n.familyMember;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final night = ref.watch(themeSettingsProvider).nightMode;
    final tapSize = night ? 64.0 : 56.0;
    final user = ref.watch(authSessionProvider);
    final snapshot = ref.watch(familyProvider);
    final family = snapshot.family;
    final isOwner = snapshot.isOwner(user?.id);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.family)),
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
            ] else if (family == null) ...[
              Text(l10n.familyHint, style: _labelStyle),
              const SizedBox(height: 32),
              LargeActionButton(
                icon: Icons.group_add,
                label: l10n.createFamily,
                onPressed: _busy ? null : _create,
              ),
              const SizedBox(height: 10),
              LargeActionButton(
                icon: Icons.vpn_key,
                label: l10n.joinFamily,
                onPressed:
                    _busy ? null : () => context.push('/family-join'),
              ),
            ] else ...[
              Text(
                family.name.isEmpty ? l10n.family : family.name,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 24),
              Text(l10n.inviteCode, style: _labelStyle),
              const SizedBox(height: 8),
              SelectableText(
                family.inviteCode,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 16),
              LargeActionButton(
                icon: Icons.copy,
                label: l10n.copyCode,
                onPressed: _busy ? null : () => _copyCode(family.inviteCode),
              ),
              const SizedBox(height: 32),
              Text(l10n.members, style: _labelStyle),
              const SizedBox(height: 8),
              for (final member in snapshot.members)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  minTileHeight: tapSize,
                  leading: Icon(
                    member.isOwner ? Icons.star : Icons.person,
                  ),
                  title: Text(
                    member.displayName.isEmpty
                        ? member.userId
                        : member.displayName,
                    style: _labelStyle,
                  ),
                  subtitle: Text(
                    [
                      _roleLabel(l10n, member.role),
                      if (user.id == member.userId) l10n.youLabel,
                    ].join(' · '),
                    style: const TextStyle(fontSize: 16),
                  ),
                  trailing: FamilyService.canRemoveMember(
                    actorUserId: user.id,
                    ownerUserId: family.ownerUserId,
                    targetUserId: member.userId,
                  )
                      ? IconButton(
                          tooltip: l10n.removeMember,
                          style: IconButton.styleFrom(
                            minimumSize: Size(tapSize, tapSize),
                          ),
                          onPressed: _busy ? null : () => _remove(member),
                          icon: const Icon(Icons.person_remove),
                        )
                      : null,
                ),
              if (!isOwner) ...[
                const SizedBox(height: 16),
                Text(l10n.familyAskOwner, style: _labelStyle),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
