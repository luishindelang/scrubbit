import 'package:flutter/material.dart';

import 'theme_spec.dart';

/// Namen der `extra-*`-Tokens aus dem ScrubbIt-DS, für `context.extraColors[…]`.
abstract final class ExtraName {
  static const success = 'success';
  static const star = 'star';
  static const importantBorder = 'importantBorder';
}

// Werte 1:1 aus ScrubbIt-DS `tokens.json` (Version 2, V2 „Clean“).
// Nutzer- und Gutschein-Farben sind Daten, keine Tokens.
const scrubbitDesign = ThemeSpec(
  seed: Color(0xFF0B566C),
  shadows: true,
  lightRoles: {
    SchemeRole.primary: Color(0xFF0B566C),
    SchemeRole.onPrimary: Color(0xFFFFFFFF),
    SchemeRole.primaryContainer: Color(0xFFCFE9F5),
    SchemeRole.onPrimaryContainer: Color(0xFF0B566C),
    SchemeRole.secondary: Color(0xFF9FDBF4),
    SchemeRole.onSecondary: Color(0xFF0F2A31),
    SchemeRole.secondaryContainer: Color(0xFFE3F4FB),
    SchemeRole.onSecondaryContainer: Color(0xFF0B566C),
    SchemeRole.tertiary: Color(0xFFF9F871),
    SchemeRole.onTertiary: Color(0xFF0F2A31),
    SchemeRole.tertiaryContainer: Color(0xFFFDFBC6),
    SchemeRole.onTertiaryContainer: Color(0xFF0F2A31),
    SchemeRole.error: Color(0xFFC2412D),
    SchemeRole.onError: Color(0xFFFFFFFF),
    SchemeRole.errorContainer: Color(0xFFFBE9E5),
    SchemeRole.onErrorContainer: Color(0xFFC2412D),
    SchemeRole.surface: Color(0xFFEEF3F2),
    SchemeRole.onSurface: Color(0xFF0F2A31),
    SchemeRole.onSurfaceVariant: Color(0xFF5B6E73),
    SchemeRole.surfaceContainerLowest: Color(0xFFFFFFFF),
    SchemeRole.surfaceContainer: Color(0xFFEEF3F2),
    SchemeRole.surfaceContainerHigh: Color(0xFFE4ECEA),
    SchemeRole.outline: Color(0xFF97AFB9),
    SchemeRole.outlineVariant: Color(0xFFD3DFDC),
    SchemeRole.inverseSurface: Color(0xFF0F2A31),
    SchemeRole.onInverseSurface: Color(0xFFFFFFFF),
    SchemeRole.shadow: Color(0xFF0F2A31),
    SchemeRole.scrim: Color.from(
      alpha: 0.36,
      red: 15 / 255,
      green: 42 / 255,
      blue: 49 / 255,
    ),
  },
  darkRoles: {
    SchemeRole.primary: Color(0xFF86D0E8),
    SchemeRole.onPrimary: Color(0xFF00323F),
    SchemeRole.primaryContainer: Color(0xFF0E4A5B),
    SchemeRole.onPrimaryContainer: Color(0xFFCDEEFB),
    SchemeRole.secondary: Color(0xFF5FB8DA),
    SchemeRole.onSecondary: Color(0xFF00222C),
    SchemeRole.secondaryContainer: Color(0xFF17414F),
    SchemeRole.onSecondaryContainer: Color(0xFFCDEEFB),
    SchemeRole.tertiary: Color(0xFFE9E25A),
    SchemeRole.onTertiary: Color(0xFF1E1C00),
    SchemeRole.tertiaryContainer: Color(0xFF3D3A10),
    SchemeRole.onTertiaryContainer: Color(0xFFFDFBC6),
    SchemeRole.error: Color(0xFFFF8A75),
    SchemeRole.onError: Color(0xFF4A0D04),
    SchemeRole.errorContainer: Color(0xFF5A1D14),
    SchemeRole.onErrorContainer: Color(0xFFFFD9D1),
    SchemeRole.surface: Color(0xFF0F1D21),
    SchemeRole.onSurface: Color(0xFFE3EEEC),
    SchemeRole.onSurfaceVariant: Color(0xFF9FB3B8),
    SchemeRole.surfaceContainerLowest: Color(0xFF16282D),
    SchemeRole.surfaceContainer: Color(0xFF1B2F35),
    SchemeRole.surfaceContainerHigh: Color(0xFF243A40),
    SchemeRole.outline: Color(0xFF5F7A82),
    SchemeRole.outlineVariant: Color(0xFF2F474E),
    SchemeRole.inverseSurface: Color(0xFFE3EEEC),
    SchemeRole.onInverseSurface: Color(0xFF0F2A31),
    SchemeRole.shadow: Color(0xFF000000),
    SchemeRole.scrim: Color.from(alpha: 0.55, red: 0, green: 0, blue: 0),
  },
  lightExtras: {
    ExtraName.success: Color(0xFF23865A),
    ExtraName.star: Color(0xFFE0A800),
    ExtraName.importantBorder: Color(0xFFE9DC3C),
  },
  darkExtras: {
    ExtraName.success: Color(0xFF5FD39A),
    ExtraName.star: Color(0xFFF2C230),
    ExtraName.importantBorder: Color(0xFFC9B220),
  },
  // Fredoka und Nunito Sans sind noch nicht eingebunden (Assets oder
  // google_fonts); bis dahin fällt Flutter auf die Systemschrift zurück.
  textStyles: {
    TextRole.displaySmall: TextStyle(
      fontFamily: _display,
      fontSize: 28,
      height: 1.2,
      fontWeight: FontWeight.w600,
    ),
    TextRole.headlineSmall: TextStyle(
      fontFamily: _display,
      fontSize: 26,
      height: 1,
      fontWeight: FontWeight.w600,
    ),
    TextRole.titleLarge: TextStyle(
      fontFamily: _display,
      fontSize: 24,
      height: 1,
      fontWeight: FontWeight.w600,
    ),
    TextRole.titleMedium: TextStyle(
      fontFamily: _display,
      fontSize: 20,
      height: 1.2,
      fontWeight: FontWeight.w600,
    ),
    TextRole.titleSmall: TextStyle(
      fontFamily: _sans,
      fontSize: 17,
      height: 1.25,
      fontWeight: FontWeight.w800,
    ),
    TextRole.bodyLarge: TextStyle(
      fontFamily: _sans,
      fontSize: 16,
      height: 1.2,
      fontWeight: FontWeight.w700,
    ),
    TextRole.bodyMedium: TextStyle(
      fontFamily: _sans,
      fontSize: 15,
      height: 1.45,
      fontWeight: FontWeight.w600,
    ),
    TextRole.bodySmall: TextStyle(
      fontFamily: _sans,
      fontSize: 13,
      height: 1.3,
      fontWeight: FontWeight.w600,
    ),
    TextRole.labelLarge: TextStyle(
      fontFamily: _sans,
      fontSize: 15,
      height: 1,
      fontWeight: FontWeight.w800,
    ),
    TextRole.labelMedium: TextStyle(
      fontFamily: _sans,
      fontSize: 14,
      height: 1,
      fontWeight: FontWeight.w800,
    ),
    // DS: in Großbuchstaben; das macht der Text selbst, kein TextStyle kann es.
    TextRole.labelSmall: TextStyle(
      fontFamily: _sans,
      fontSize: 13,
      height: 1.2,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.6,
    ),
  },
);

const _display = 'Fredoka';
const _sans = 'Nunito Sans';
