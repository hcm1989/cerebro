import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'lumen_surface.dart';

class HomeActionTile extends StatelessWidget {
  const HomeActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return LumenSurface(
      glow: true,
      onTap: onTap,
      minHeight: 112,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          LumenIconWell(icon: icon),
          const SizedBox(height: 12),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              letterSpacing: 0.4,
              fontWeight: FontWeight.w600,
              color: dark ? AppColors.onSurface : AppColors.lightText,
            ),
          ),
        ],
      ),
    );
  }
}

class HomeSecondaryItem extends StatelessWidget {
  const HomeSecondaryItem({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return LumenSurface(
      radius: 16,
      onTap: onTap,
      minHeight: 56,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          LumenIconWell(icon: icon, size: 28, iconSize: 16),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 0.2,
              fontWeight: FontWeight.w600,
              color: dark ? AppColors.onSurface : AppColors.lightText,
            ),
          ),
        ],
      ),
    );
  }
}
