import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';

bool isDarkSurface(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

Color compactBorder(BuildContext context) {
  return isDarkSurface(context)
      ? AppColors.border
      : Theme.of(context).colorScheme.outline.withValues(alpha: 0.35);
}

Color compactFill(BuildContext context) {
  return isDarkSurface(context)
      ? AppColors.surfaceAlt
      : Theme.of(context).colorScheme.surfaceContainerHighest;
}

Color compactAccent(BuildContext context) {
  return isDarkSurface(context)
      ? AppColors.accent
      : Theme.of(context).colorScheme.primary;
}

BoxDecoration compactTileDecoration(BuildContext context) {
  final dark = isDarkSurface(context);
  return BoxDecoration(
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: compactBorder(context)),
    gradient: dark
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.tileTop, AppColors.tileBottom],
          )
        : null,
    color: dark ? null : compactFill(context),
  );
}

class CompactChoiceChip extends StatelessWidget {
  const CompactChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final dark = isDarkSurface(context);
    final accent = compactAccent(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onSelected,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: selected
                ? accent.withValues(alpha: dark ? 0.22 : 0.18)
                : compactFill(context),
            border: Border.all(
              color: selected ? accent : compactBorder(context),
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    letterSpacing: 0.2,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected
                        ? (dark ? AppColors.accent : accent)
                        : (dark
                            ? AppColors.onSurface
                            : Theme.of(context).colorScheme.onSurface),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MetricChip extends StatelessWidget {
  const MetricChip({
    super.key,
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final dark = isDarkSurface(context);
    return DecoratedBox(
      decoration: compactTileDecoration(context),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                  color: dark
                      ? AppColors.accent
                      : Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 0.2,
                  color: dark
                      ? AppColors.muted
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CompactField extends StatelessWidget {
  const CompactField({
    super.key,
    required this.controller,
    required this.hint,
    this.keyboardType,
    this.inputFormatters,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final dark = isDarkSurface(context);
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 16, letterSpacing: 0.15),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: dark ? AppColors.muted : Theme.of(context).hintColor,
        ),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        filled: true,
        fillColor: compactFill(context),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: compactBorder(context)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: compactBorder(context)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: compactAccent(context)),
        ),
      ),
    );
  }
}

class CircleStepButton extends StatelessWidget {
  const CircleStepButton({
    super.key,
    required this.icon,
    required this.onPressed,
  });

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final accent = compactAccent(context);
    return IconButton.filledTonal(
      onPressed: onPressed,
      icon: Icon(icon, size: 22),
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        maximumSize: const Size(48, 48),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const CircleBorder(),
        backgroundColor: compactFill(context),
        foregroundColor: accent,
      ),
    );
  }
}
