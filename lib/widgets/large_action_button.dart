import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/theme_settings_provider.dart';

class LargeActionButton extends ConsumerWidget {
  const LargeActionButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
    this.height,
    this.backgroundColor,
    this.foregroundColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final double? height;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nightMode = ref.watch(themeSettingsProvider).nightMode;
    final minHeight = height ?? (nightMode ? 88.0 : 72.0);

    return SizedBox(
      width: double.infinity,
      height: minHeight,
      child: FilledButton(
        style: FilledButton.styleFrom(
          minimumSize: Size(double.infinity, minHeight),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32),
            const SizedBox(width: 16),
            Text(
              label,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
