import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/diaper.dart';
import '../providers/diaper_provider.dart';
import '../widgets/large_action_button.dart';

class DiaperFormScreen extends ConsumerWidget {
  const DiaperFormScreen({super.key});

  void _save(BuildContext context, WidgetRef ref, DiaperKind kind) {
    ref
        .read(diaperListProvider.notifier)
        .add(Diaper(id: '', kind: kind, at: DateTime.now()));
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.diaper)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.tapToSaveNow,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 24),
              LargeActionButton(
                icon: Icons.water_drop,
                label: l10n.wet,
                onPressed: () => _save(context, ref, DiaperKind.wet),
              ),
              const SizedBox(height: 12),
              LargeActionButton(
                icon: Icons.baby_changing_station,
                label: l10n.dirty,
                onPressed: () => _save(context, ref, DiaperKind.dirty),
              ),
              const SizedBox(height: 12),
              LargeActionButton(
                icon: Icons.layers,
                label: l10n.both,
                onPressed: () => _save(context, ref, DiaperKind.both),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
