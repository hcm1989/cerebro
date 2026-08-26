import 'package:flutter/material.dart';

class NightTheme {
  static const Color _seed = Color(0xFF80CBC4);
  static const Color _background = Color(0xFF050505);
  static const Color _surface = Color(0xFF101010);
  static const Color _onSurface = Color(0xFFF5F5F5);
  static const Color _divider = Color(0xFF2A2A2A);
  static const Size _minTap = Size(64, 64);

  static ThemeData get data {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.dark,
    ).copyWith(
      surface: _surface,
      onSurface: _onSurface,
      onSurfaceVariant: const Color(0xFFE6E6E6),
      primary: _seed,
      onPrimary: const Color(0xFF00332E),
      outline: const Color(0xFFB8B8B8),
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: _background,
      visualDensity: VisualDensity.comfortable,
      splashFactory: NoSplash.splashFactory,
      dividerColor: _divider,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        bodyLarge: base.textTheme.bodyLarge?.copyWith(
          fontSize: 18,
          height: 1.4,
          color: _onSurface,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: _onSurface,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: _surface,
        foregroundColor: _onSurface,
        elevation: 0,
      ),
      cardTheme: const CardThemeData(
        color: Color(0xFF161616),
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(color: _divider),
      navigationBarTheme: const NavigationBarThemeData(
        height: 72,
        backgroundColor: _surface,
        labelTextStyle: WidgetStatePropertyAll(TextStyle(fontSize: 16)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: _minTap),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(minimumSize: _minTap),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: _minTap),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: _minTap),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: _minTap),
      ),
      chipTheme: const ChipThemeData(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        labelPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        labelStyle: TextStyle(fontSize: 18),
      ),
    );
  }
}
