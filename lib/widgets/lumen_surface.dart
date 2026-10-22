import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Glass panel with a filament edge. Dark mode carries a soft cyan glow;
/// light mode stays a quiet white card so daytime use stays readable.
class LumenSurface extends StatelessWidget {
  const LumenSurface({
    super.key,
    required this.child,
    this.onTap,
    this.radius = 22,
    this.padding,
    this.minHeight,
    this.glow = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final double? minHeight;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final shape = BorderRadius.circular(radius);
    final accent = dark ? AppColors.accent : AppColors.lightNavSelected;

    final fill = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        gradient: dark
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.tileTop, AppColors.tileBottom],
              )
            : null,
        color: dark ? null : AppColors.lightCard,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight ?? 0, minWidth: 48),
        child: padding == null
            ? child
            : Padding(padding: padding!, child: child),
      ),
    );

    final framed = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? [
                  accent.withValues(alpha: glow ? 0.72 : 0.34),
                  Colors.white.withValues(alpha: 0.12),
                  accent.withValues(alpha: glow ? 0.18 : 0.06),
                ]
              : const [AppColors.lightBorder, AppColors.lightBorder],
        ),
        boxShadow: glow && dark
            ? [
                BoxShadow(
                  color: accent.withValues(alpha: 0.18),
                  blurRadius: 22,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(1),
        child: ClipRRect(borderRadius: shape, child: fill),
      ),
    );

    if (onTap == null) return framed;

    return Material(
      color: Colors.transparent,
      child: InkWell(onTap: onTap, borderRadius: shape, child: framed),
    );
  }
}

class LumenIconWell extends StatelessWidget {
  const LumenIconWell({
    super.key,
    required this.icon,
    this.size = 44,
    this.iconSize = 22,
  });

  final IconData icon;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = dark ? AppColors.accent : AppColors.lightNavSelected;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: accent.withValues(alpha: dark ? 0.14 : 0.10),
        border: Border.all(color: accent.withValues(alpha: dark ? 0.45 : 0.28)),
        boxShadow: dark
            ? [BoxShadow(color: accent.withValues(alpha: 0.28), blurRadius: 14)]
            : null,
      ),
      child: Icon(icon, size: iconSize, color: accent),
    );
  }
}

/// Soft cyan bloom behind a screen. Sits in a [Stack] and ignores pointers.
class AmbientBloom extends StatelessWidget {
  const AmbientBloom({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final color = dark ? AppColors.accent : AppColors.lightNavSelected;
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -120,
            right: -80,
            child: _orb(color, 320, dark ? 0.16 : 0.10),
          ),
          Positioned(
            top: 180,
            left: -140,
            child: _orb(color, 240, dark ? 0.07 : 0.05),
          ),
        ],
      ),
    );
  }

  Widget _orb(Color color, double size, double alpha) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}
