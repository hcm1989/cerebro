import 'dart:io';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/baby_scope.dart';
import 'compact_ui.dart';

class BabyAvatar extends StatelessWidget {
  const BabyAvatar({
    super.key,
    required this.name,
    this.photoPath,
    this.radius = 18,
  });

  final String name;
  final String? photoPath;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final path = photoPath;
    if (path != null && path.isNotEmpty) {
      final file = File(path);
      if (file.existsSync()) {
        return CircleAvatar(
          radius: radius,
          backgroundImage: FileImage(file),
        );
      }
    }
    final dark = isDarkSurface(context);
    final accent = compactAccent(context);
    final initial = _initial(name);
    return CircleAvatar(
      radius: radius,
      backgroundColor: accent.withValues(alpha: dark ? 0.22 : 0.18),
      child: Text(
        initial,
        style: TextStyle(
          fontSize: radius * 0.9,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
          color: dark ? AppColors.accent : AppColors.lightNavSelected,
        ),
      ),
    );
  }

  static String _initial(String name) {
    final first = babyFirstName(name, '');
    if (first.isEmpty) return '?';
    return first.substring(0, 1).toUpperCase();
  }
}
