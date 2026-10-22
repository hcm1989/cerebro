import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';

bool isDarkSurface(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

Color compactBorder(BuildContext context) {
  return isDarkSurface(context) ? AppColors.border : AppColors.lightBorder;
}

Color compactFill(BuildContext context) {
  return isDarkSurface(context) ? AppColors.surfaceAlt : AppColors.lightCard;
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
    this.fillWidth = false,
    this.minHeight = 40,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;
  final bool fillWidth;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final dark = isDarkSurface(context);
    final accent = compactAccent(context);
    final fill = compactFill(context);
    final background = selected
        ? Color.alphaBlend(accent.withValues(alpha: dark ? 0.22 : 0.18), fill)
        : fill;
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onSelected,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          width: fillWidth ? double.infinity : null,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: background,
            border: Border.all(
              color: selected ? accent : compactBorder(context),
            ),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight, minWidth: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Center(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    letterSpacing: 0.15,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected
                        ? (dark ? AppColors.accent : AppColors.lightNavSelected)
                        : (dark ? AppColors.onSurface : AppColors.lightText),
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
  const MetricChip({super.key, required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final dark = isDarkSurface(context);
    final valueColor = dark
        ? AppColors.accent
        : Theme.of(context).colorScheme.primary;
    return DecoratedBox(
      decoration: compactTileDecoration(context),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                    color: valueColor,
                  ),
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
    this.textCapitalization = TextCapitalization.none,
    this.focusNode,
  });

  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;
  final TextCapitalization textCapitalization;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final dark = isDarkSurface(context);
    return TextField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      textCapitalization: textCapitalization,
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

class CompactRecordScaffold extends StatelessWidget {
  const CompactRecordScaffold({
    super.key,
    required this.title,
    required this.cancelLabel,
    required this.onCancel,
    required this.saveLabel,
    required this.onSave,
    required this.children,
    this.extraActions,
  });

  final String title;
  final String cancelLabel;
  final VoidCallback onCancel;
  final String saveLabel;
  final VoidCallback onSave;
  final List<Widget> children;
  final List<Widget>? extraActions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(
            letterSpacing: 0.2,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          ...?extraActions,
          TextButton(onPressed: onCancel, child: Text(cancelLabel)),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              children: children,
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: onSave,
                  child: Text(
                    saveLabel,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CompactSegmented<T extends Object> extends StatelessWidget {
  const CompactSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  final List<ButtonSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<T>(
        showSelectedIcon: false,
        segments: segments,
        selected: {selected},
        onSelectionChanged: (next) {
          if (next.isEmpty) return;
          onChanged(next.single);
        },
        style: const ButtonStyle(
          visualDensity: VisualDensity.compact,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          minimumSize: WidgetStatePropertyAll(Size(48, 40)),
        ),
      ),
    );
  }
}

class CompactEqualChips extends StatelessWidget {
  const CompactEqualChips({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(child: children[i]),
        ],
      ],
    );
  }
}

class CompactWrapChips extends StatelessWidget {
  const CompactWrapChips({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 6, runSpacing: 6, children: children);
  }
}

class CompactStepperRow extends StatelessWidget {
  const CompactStepperRow({
    super.key,
    required this.label,
    required this.onMinus,
    required this.onPlus,
    this.onMinusLongPress,
    this.onPlusLongPress,
  });

  final String label;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;
  final VoidCallback? onMinusLongPress;
  final VoidCallback? onPlusLongPress;

  @override
  Widget build(BuildContext context) {
    final dark = isDarkSurface(context);
    return Row(
      children: [
        CircleStepButton(
          icon: Icons.remove,
          onPressed: onMinus,
          onLongPress: onMinusLongPress,
        ),
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
              color: dark ? AppColors.onSurface : AppColors.lightText,
            ),
          ),
        ),
        CircleStepButton(
          icon: Icons.add,
          onPressed: onPlus,
          onLongPress: onPlusLongPress,
        ),
      ],
    );
  }
}

class CompactPageScaffold extends StatelessWidget {
  const CompactPageScaffold({
    super.key,
    required this.title,
    required this.children,
    this.actions,
    this.floatingActionButton,
  });

  final String title;
  final List<Widget> children;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(
            letterSpacing: 0.2,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: actions,
      ),
      floatingActionButton: floatingActionButton,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: children,
      ),
    );
  }
}

class CompactEntryRow extends StatelessWidget {
  const CompactEntryRow({
    super.key,
    required this.title,
    this.icon,
    this.subtitle,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.trailing,
  });

  final IconData? icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final dark = isDarkSurface(context);
    final muted = dark ? AppColors.muted : AppColors.lightMuted;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap ?? onEdit,
        borderRadius: BorderRadius.circular(14),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 22, color: compactAccent(context)),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          letterSpacing: 0.15,
                          fontWeight: FontWeight.w600,
                          color: dark
                              ? AppColors.onSurface
                              : AppColors.lightText,
                        ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty)
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: muted),
                        ),
                    ],
                  ),
                ),
                ?trailing,
                if (onEdit != null)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    iconSize: 20,
                    color: muted,
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                  ),
                if (onDelete != null)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    iconSize: 20,
                    color: Theme.of(context).colorScheme.error
                        .withValues(alpha: 0.85),
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CompactDualButtons extends StatelessWidget {
  const CompactDualButtons({
    super.key,
    required this.primaryLabel,
    required this.onPrimary,
    required this.secondaryLabel,
    required this.onSecondary,
  });

  final String primaryLabel;
  final VoidCallback? onPrimary;
  final String secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 44,
            child: FilledButton(
              onPressed: onPrimary,
              child: Text(primaryLabel),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: SizedBox(
            height: 44,
            child: OutlinedButton(
              onPressed: onSecondary,
              child: Text(secondaryLabel),
            ),
          ),
        ),
      ],
    );
  }
}

class CompactSwitchTile extends StatelessWidget {
  const CompactSwitchTile({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      title: Text(
        label,
        style: const TextStyle(fontSize: 15, letterSpacing: 0.15),
      ),
      value: value,
      onChanged: onChanged,
    );
  }
}

class CircleStepButton extends StatelessWidget {
  const CircleStepButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.onLongPress,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final accent = compactAccent(context);
    return Material(
      color: compactFill(context),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        onLongPress: onPressed == null ? null : onLongPress,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, size: 22, color: accent),
        ),
      ),
    );
  }
}
