import 'package:flutter/material.dart';

/// Design tokens RumahKita — dipetakan 1:1 dari CSS `:root` (palet resmi SPEC MASTER).
class RkColors {
  // Warna merek (sama di light & dark, kecuali gold sedikit berbeda di dark)
  static const gold = Color(0xFFC9A227);
  static const goldDark = Color(0xFFA98518);
  static const teal = Color(0xFF3E6B63);
  static const maroon = Color(0xFF8C4A4A);
  static const sage = Color(0xFF7E8C6A);
  static const clay = Color(0xFFB5713F);
  static const income = Color(0xFF4E7A5A);
  static const expense = Color(0xFFB5544E);

  // ---- Light ----
  static const lBg = Color(0xFFF6F1E7);
  static const lCard = Color(0xFFFFFDF8);
  static const lInk = Color(0xFF3A342A);
  static const lInkSoft = Color(0xFF8A8172);
  static const lLine = Color(0xFFEAE1CE);
  static const lSurface = Color(0xFFFFFDF8);
  static const lSurfaceHigh = Color(0xFFF1EADB);

  // ---- Dark ----
  static const dBg = Color(0xFF1E1B16);
  static const dCard = Color(0xFF29241D);
  static const dInk = Color(0xFFF1E9D8);
  static const dInkSoft = Color(0xFFB4A98F);
  static const dLine = Color(0xFF3C352A);
  static const dGold = Color(0xFFD9B94A);
  static const dSurface = Color(0xFF29241D);
  static const dSurfaceHigh = Color(0xFF332C22);
}

/// Radii dari CSS: --radiusSm/Md/Lg
class RkRadius {
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 22.0;
  static const pill = 999.0;
}

/// Palet aktif yang bergantung pada brightness. Diakses lewat context extension.
class RkPalette {
  final Color bg,
      card,
      ink,
      inkSoft,
      line,
      surface,
      surfaceHigh,
      gold,
      goldTint;
  final Brightness brightness;

  const RkPalette({
    required this.bg,
    required this.card,
    required this.ink,
    required this.inkSoft,
    required this.line,
    required this.surface,
    required this.surfaceHigh,
    required this.gold,
    required this.goldTint,
    required this.brightness,
  });

  static const light = RkPalette(
    bg: RkColors.lBg,
    card: RkColors.lCard,
    ink: RkColors.lInk,
    inkSoft: RkColors.lInkSoft,
    line: RkColors.lLine,
    surface: RkColors.lSurface,
    surfaceHigh: RkColors.lSurfaceHigh,
    gold: RkColors.gold,
    goldTint: Color(0x24C9A227), // rgba(201,162,39,.14)
    brightness: Brightness.light,
  );

  static const dark = RkPalette(
    bg: RkColors.dBg,
    card: RkColors.dCard,
    ink: RkColors.dInk,
    inkSoft: RkColors.dInkSoft,
    line: RkColors.dLine,
    surface: RkColors.dSurface,
    surfaceHigh: RkColors.dSurfaceHigh,
    gold: RkColors.dGold,
    goldTint: Color(0x29D9B94A), // rgba(217,185,74,.16)
    brightness: Brightness.dark,
  );
}

/// Shadow lembut dari CSS --shadow
List<BoxShadow> rkShadow(Brightness b) => [
      BoxShadow(
        color: b == Brightness.dark
            ? Colors.black.withOpacity(0.35)
            : const Color(0xFF3A342A).withOpacity(0.06),
        blurRadius: 18,
        offset: const Offset(0, 6),
      ),
    ];
