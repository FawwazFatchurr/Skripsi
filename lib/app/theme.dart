import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'colors.dart';

class AppTheme {
  static ThemeData of(AppColors c) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: c.isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: c.bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: c.accent,
        brightness: c.isDark ? Brightness.dark : Brightness.light,
        surface: c.surface,
        primary: c.accent,
      ),
      splashColor: c.accent.withValues(alpha: 0.08),
      highlightColor: Colors.transparent,
      extensions: [c],
    );
    return base.copyWith(textTheme: GoogleFonts.robotoTextTheme(base.textTheme));
  }

  static final dark = of(AppColors.dark);
  static final light = of(AppColors.light);
}
