import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../l10n/app_localizations.dart';
import '../models/mother_walk.dart';
import '../providers/mother_walk_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../providers/walk_tracker_provider.dart';
import '../services/location_client.dart';
import '../utils/duration_format.dart';
import '../widgets/large_action_button.dart';

class MotherWalkTrackScreen extends ConsumerStatefulWidget {
  const MotherWalkTrackScreen({super.key});

  @override
  ConsumerState<MotherWalkTrackScreen> createState() =>
      _MotherWalkTrackScreenState();
}

class _MotherWalkTrackScreenState extends ConsumerState<MotherWalkTrackScreen> {
  var _bootstrapped = false;
  var _finishing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _bootstrap();
    });
  }

  @override
  void dispose() {
    _setWakelock(false);
    super.dispose();
  }

  Future<void> _bootstrap() async {
    if (_bootstrapped) return;
    _bootstrapped = true;
    final tracker = ref.read(walkTrackerProvider.notifier);
    final current = ref.read(walkTrackerProvider);
    if (current.draftLost) {
      _toast(AppLocalizations.of(context).walkDraftLost);
    }
    if (current.isActive) {
      _syncWakelock(current);
      if (current.recovered) {
        _toast(AppLocalizations.of(context).walkRecovered);
      }
      return;
    }
    final access = await tracker.start();
    if (!mounted) return;
    if (access != LocationAccess.granted) {
      await _handleAccessDenied(access);
    } else {
      _syncWakelock(ref.read(walkTrackerProvider));
    }
  }

  void _syncWakelock(WalkTrackerState next) {
    _setWakelock(next.isActive);
  }

  void _setWakelock(bool on) {
    try {
      final future = on ? WakelockPlus.enable() : WakelockPlus.disable();
      future.catchError((_) {});
    } catch (_) {}
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handleAccessDenied(LocationAccess access) async {
    final l10n = AppLocalizations.of(context);
    final message = access == LocationAccess.serviceDisabled
        ? l10n.locationDisabled
        : l10n.locationPermissionDenied;
    final manual = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.walk),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.enterManually),
            ),
          ],
        );
      },
    );
    if (!mounted) return;
    if (manual == true) {
      context.pushReplacement('/mother-walk');
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go('/mother');
    }
  }

  Future<void> _onResume() async {
    final access = await ref.read(walkTrackerProvider.notifier).resume();
    if (!mounted) return;
    if (access != LocationAccess.granted) {
      await _handleAccessDenied(access);
    }
  }

  Future<void> _onFinish() async {
    if (_finishing) return;
    _finishing = true;
    final walk = ref.read(walkTrackerProvider.notifier).finish();
    if (walk == null) {
      _finishing = false;
      return;
    }
    final action = await showModalBottomSheet<_FinishAction>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _FinishSheet(walk: walk),
    );
    if (!mounted) {
      return;
    }
    if (action == _FinishAction.save) {
      ref.read(motherWalkListProvider.notifier).add(walk);
      ref.read(walkTrackerProvider.notifier).saveCompleted();
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/mother');
      }
    } else if (action == _FinishAction.discard) {
      ref.read(walkTrackerProvider.notifier).discard();
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/mother');
      }
    } else {
      _finishing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final night = ref.watch(themeSettingsProvider).nightMode;
    final tracking = ref.watch(walkTrackerProvider);
    ref.listen(walkTrackerProvider, (previous, next) {
      _syncWakelock(next);
    });
    final kmText = NumberFormat('0.00', locale).format(tracking.distanceKm);
    final requesting = tracking.phase == WalkPhase.requesting;
    final idle = tracking.phase == WalkPhase.idle;
    final running = tracking.phase == WalkPhase.running;
    final paused = tracking.phase == WalkPhase.paused;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.walk)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Text(
                paused
                    ? l10n.trackingPaused
                    : running
                    ? l10n.trackingActive
                    : l10n.walk,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 24),
              Text(
                formatClockDuration(tracking.elapsed),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: night ? 64 : 56,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.kilometers(kmText),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (requesting)
                const Center(child: CircularProgressIndicator())
              else ...[
                if (idle)
                  LargeActionButton(
                    icon: Icons.play_arrow,
                    label: l10n.startWalk,
                    onPressed: () async {
                      final access =
                          await ref.read(walkTrackerProvider.notifier).start();
                      if (!mounted) return;
                      if (access != LocationAccess.granted) {
                        await _handleAccessDenied(access);
                      }
                    },
                  ),
                if (running)
                  LargeActionButton(
                    icon: Icons.pause,
                    label: l10n.pause,
                    onPressed: () =>
                        ref.read(walkTrackerProvider.notifier).pause(),
                  ),
                if (paused)
                  LargeActionButton(
                    icon: Icons.play_arrow,
                    label: l10n.resume,
                    onPressed: _onResume,
                  ),
                if (tracking.isActive) ...[
                  const SizedBox(height: 10),
                  LargeActionButton(
                    icon: Icons.stop,
                    label: l10n.finish,
                    onPressed: _onFinish,
                  ),
                ],
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: night ? 64 : 56,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size(double.infinity, night ? 64 : 56),
                    ),
                    onPressed: () => context.push('/mother-walk'),
                    child: Text(
                      l10n.enterManually,
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

enum _FinishAction { save, discard }

class _FinishSheet extends StatelessWidget {
  const _FinishSheet({required this.walk});

  final MotherWalk walk;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final time = DateFormat.Hm(locale);
    final kmText = NumberFormat('0.00', locale).format(walk.distanceKm);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.confirmSaveWalk,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Text(
            l10n.kilometers(kmText),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            '${l10n.duration} · ${formatHoursMinutes(walk.duration)}',
            style: const TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            '${time.format(walk.startedAt)} – ${time.format(walk.endedAt)}',
            style: const TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(l10n.walkSourceGps, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 24),
          LargeActionButton(
            icon: Icons.check,
            label: l10n.save,
            onPressed: () => Navigator.of(context).pop(_FinishAction.save),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 64,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 64),
              ),
              onPressed: () =>
                  Navigator.of(context).pop(_FinishAction.discard),
              child: Text(
                l10n.discard,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
