import 'package:flutter/material.dart';

/// Design tokens taken from the Figma file (Dark and Light palettes).
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.isDark,
    required this.bg,
    required this.surface,
    required this.badge,
    required this.container,
    required this.divider,
    required this.text,
    required this.muted,
    required this.accent,
    required this.onAccent,
    required this.switchBg,
    required this.tool,
    required this.toolActive,
    required this.dashed,
    required this.cardBorder,
    required this.sheetCard,
    required this.sheetBorder,
    required this.danger,
    required this.scrim,
  });

  final bool isDark;
  final Color bg, surface, badge, container, divider, text, muted, accent, onAccent;
  final Color switchBg, tool, toolActive, dashed, cardBorder, sheetCard, sheetBorder, danger, scrim;

  static const dark = AppColors(
    isDark: true,
    bg: Color(0xFF101615),
    surface: Color(0xFF1B2521),
    badge: Color(0xFF222E28),
    container: Color(0xFF293E32),
    divider: Color(0xFF35453C),
    text: Color(0xFFF0F5F1),
    muted: Color(0xFFAFBDB5),
    accent: Color(0xFFB6ECCD),
    onAccent: Color(0xFF123326),
    switchBg: Color(0xFF293630),
    tool: Color(0xFF1E2825),
    toolActive: Color(0xFF293630),
    dashed: Color(0xFF6D8C7A),
    cardBorder: Colors.transparent,
    sheetCard: Color(0xFF232F2A),
    sheetBorder: Color(0xFF33433B),
    danger: Color(0xFFFF8A8A),
    scrim: Color(0x99000000),
  );

  static const light = AppColors(
    isDark: false,
    bg: Color(0xFFE9EFEE),
    surface: Color(0xFFFFFFFF),
    badge: Color(0xFFD1DDD7),
    container: Color(0xFFC1D6CA),
    divider: Color(0xFFBACAC1),
    text: Color(0xFF0A0F0B),
    muted: Color(0xFF425048),
    accent: Color(0xFF13492A),
    onAccent: Color(0xFFCCEDE0),
    switchBg: Color(0xFFC9D6D0),
    tool: Color(0xFFD7E1DE),
    toolActive: Color(0xFFC9D6D0),
    dashed: Color(0xFFC5D4CB),
    cardBorder: Color(0xFFC5D4CB),
    sheetCard: Color(0xFFF3F7F5),
    sheetBorder: Color(0xFFCBD7D0),
    danger: Color(0xFFB3261E),
    scrim: Color(0x730A0F0B),
  );

  /// Same in both themes (camera overlays, destructive button).
  static const overlay = Color(0xEB14221E); // rgba(20,34,30,0.92)
  static const overlayBorder = Color(0xFF3D4B44);
  static const dangerFill = Color(0xFFD93636);

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) =>
      other is AppColors ? (t < 0.5 ? this : other) : this;
}
