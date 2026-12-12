import 'package:flutter/material.dart';

/// Colors taken from the Figma kit (orange gradient + near-black surfaces).
class AppColors {
  static const orange = Color(0xFFFF7A3D);
  static const orangeDeep = Color(0xFFFF6B2C);
  static const amber = Color(0xFFFFA62B);
  static const green = Color(0xFF2ECC71);
  static const red = Color(0xFFE5484D);

  static const gradient = LinearGradient(
    colors: [orangeDeep, amber],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}

/// Theme-dependent colors, accessed via `context.c`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Color bg;
  final Color surface;
  final Color surfaceAlt;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color chipBg;

  const AppPalette({
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.chipBg,
  });

  static const dark = AppPalette(
    bg: Color(0xFF0B0B0C),
    surface: Color(0xFF151517),
    surfaceAlt: Color(0xFF1D1D20),
    border: Color(0xFF2A2A2E),
    textPrimary: Colors.white,
    textSecondary: Color(0xFF9A9AA2),
    chipBg: Color(0xFF1A1A1D),
  );

  static const light = AppPalette(
    bg: Color(0xFFF7F7F8),
    surface: Colors.white,
    surfaceAlt: Color(0xFFF0F0F2),
    border: Color(0xFFE3E3E8),
    textPrimary: Color(0xFF111114),
    textSecondary: Color(0xFF6B6B75),
    chipBg: Color(0xFFF0F0F2),
  );

  @override
  AppPalette copyWith({Color? bg, Color? surface, Color? surfaceAlt, Color? border, Color? textPrimary, Color? textSecondary, Color? chipBg}) =>
      AppPalette(
        bg: bg ?? this.bg,
        surface: surface ?? this.surface,
        surfaceAlt: surfaceAlt ?? this.surfaceAlt,
        border: border ?? this.border,
        textPrimary: textPrimary ?? this.textPrimary,
        textSecondary: textSecondary ?? this.textSecondary,
        chipBg: chipBg ?? this.chipBg,
      );

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      chipBg: Color.lerp(chipBg, other.chipBg, t)!,
    );
  }
}

extension PaletteX on BuildContext {
  AppPalette get c => Theme.of(this).extension<AppPalette>()!;
}
