import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/material.dart';

import 'app_theme.dart';

/// `contrastLevel` für `ColorScheme.fromSeed` (0 = normal, 1 = maximal).
enum ThemeContrast {
  normal(0),
  medium(0.5),
  high(1);

  const ThemeContrast(this.level);

  final double level;
}

/// Farbrollen, die ein Design einzeln überschreiben kann.
enum ThemeColorRole { primary, secondary, tertiary, surface, error }

/// Rollen eines `ColorScheme`, die ein Design-System exakt vorgeben kann.
enum SchemeRole {
  primary,
  onPrimary,
  primaryContainer,
  onPrimaryContainer,
  primaryFixed,
  primaryFixedDim,
  onPrimaryFixed,
  onPrimaryFixedVariant,
  secondary,
  onSecondary,
  secondaryContainer,
  onSecondaryContainer,
  secondaryFixed,
  secondaryFixedDim,
  onSecondaryFixed,
  onSecondaryFixedVariant,
  tertiary,
  onTertiary,
  tertiaryContainer,
  onTertiaryContainer,
  tertiaryFixed,
  tertiaryFixedDim,
  onTertiaryFixed,
  onTertiaryFixedVariant,
  error,
  onError,
  errorContainer,
  onErrorContainer,
  surface,
  onSurface,
  surfaceDim,
  surfaceBright,
  surfaceContainerLowest,
  surfaceContainerLow,
  surfaceContainer,
  surfaceContainerHigh,
  surfaceContainerHighest,
  onSurfaceVariant,
  outline,
  outlineVariant,
  shadow,
  scrim,
  inverseSurface,
  onInverseSurface,
  inversePrimary,
  surfaceTint;

  Color colorIn(ColorScheme scheme) => switch (this) {
    SchemeRole.primary => scheme.primary,
    SchemeRole.onPrimary => scheme.onPrimary,
    SchemeRole.primaryContainer => scheme.primaryContainer,
    SchemeRole.onPrimaryContainer => scheme.onPrimaryContainer,
    SchemeRole.primaryFixed => scheme.primaryFixed,
    SchemeRole.primaryFixedDim => scheme.primaryFixedDim,
    SchemeRole.onPrimaryFixed => scheme.onPrimaryFixed,
    SchemeRole.onPrimaryFixedVariant => scheme.onPrimaryFixedVariant,
    SchemeRole.secondary => scheme.secondary,
    SchemeRole.onSecondary => scheme.onSecondary,
    SchemeRole.secondaryContainer => scheme.secondaryContainer,
    SchemeRole.onSecondaryContainer => scheme.onSecondaryContainer,
    SchemeRole.secondaryFixed => scheme.secondaryFixed,
    SchemeRole.secondaryFixedDim => scheme.secondaryFixedDim,
    SchemeRole.onSecondaryFixed => scheme.onSecondaryFixed,
    SchemeRole.onSecondaryFixedVariant => scheme.onSecondaryFixedVariant,
    SchemeRole.tertiary => scheme.tertiary,
    SchemeRole.onTertiary => scheme.onTertiary,
    SchemeRole.tertiaryContainer => scheme.tertiaryContainer,
    SchemeRole.onTertiaryContainer => scheme.onTertiaryContainer,
    SchemeRole.tertiaryFixed => scheme.tertiaryFixed,
    SchemeRole.tertiaryFixedDim => scheme.tertiaryFixedDim,
    SchemeRole.onTertiaryFixed => scheme.onTertiaryFixed,
    SchemeRole.onTertiaryFixedVariant => scheme.onTertiaryFixedVariant,
    SchemeRole.error => scheme.error,
    SchemeRole.onError => scheme.onError,
    SchemeRole.errorContainer => scheme.errorContainer,
    SchemeRole.onErrorContainer => scheme.onErrorContainer,
    SchemeRole.surface => scheme.surface,
    SchemeRole.onSurface => scheme.onSurface,
    SchemeRole.surfaceDim => scheme.surfaceDim,
    SchemeRole.surfaceBright => scheme.surfaceBright,
    SchemeRole.surfaceContainerLowest => scheme.surfaceContainerLowest,
    SchemeRole.surfaceContainerLow => scheme.surfaceContainerLow,
    SchemeRole.surfaceContainer => scheme.surfaceContainer,
    SchemeRole.surfaceContainerHigh => scheme.surfaceContainerHigh,
    SchemeRole.surfaceContainerHighest => scheme.surfaceContainerHighest,
    SchemeRole.onSurfaceVariant => scheme.onSurfaceVariant,
    SchemeRole.outline => scheme.outline,
    SchemeRole.outlineVariant => scheme.outlineVariant,
    SchemeRole.shadow => scheme.shadow,
    SchemeRole.scrim => scheme.scrim,
    SchemeRole.inverseSurface => scheme.inverseSurface,
    SchemeRole.onInverseSurface => scheme.onInverseSurface,
    SchemeRole.inversePrimary => scheme.inversePrimary,
    SchemeRole.surfaceTint => scheme.surfaceTint,
  };

  ColorScheme applyTo(ColorScheme scheme, Color color) => switch (this) {
    SchemeRole.primary => scheme.copyWith(primary: color),
    SchemeRole.onPrimary => scheme.copyWith(onPrimary: color),
    SchemeRole.primaryContainer => scheme.copyWith(primaryContainer: color),
    SchemeRole.onPrimaryContainer => scheme.copyWith(onPrimaryContainer: color),
    SchemeRole.primaryFixed => scheme.copyWith(primaryFixed: color),
    SchemeRole.primaryFixedDim => scheme.copyWith(primaryFixedDim: color),
    SchemeRole.onPrimaryFixed => scheme.copyWith(onPrimaryFixed: color),
    SchemeRole.onPrimaryFixedVariant => scheme.copyWith(
      onPrimaryFixedVariant: color,
    ),
    SchemeRole.secondary => scheme.copyWith(secondary: color),
    SchemeRole.onSecondary => scheme.copyWith(onSecondary: color),
    SchemeRole.secondaryContainer => scheme.copyWith(secondaryContainer: color),
    SchemeRole.onSecondaryContainer => scheme.copyWith(
      onSecondaryContainer: color,
    ),
    SchemeRole.secondaryFixed => scheme.copyWith(secondaryFixed: color),
    SchemeRole.secondaryFixedDim => scheme.copyWith(secondaryFixedDim: color),
    SchemeRole.onSecondaryFixed => scheme.copyWith(onSecondaryFixed: color),
    SchemeRole.onSecondaryFixedVariant => scheme.copyWith(
      onSecondaryFixedVariant: color,
    ),
    SchemeRole.tertiary => scheme.copyWith(tertiary: color),
    SchemeRole.onTertiary => scheme.copyWith(onTertiary: color),
    SchemeRole.tertiaryContainer => scheme.copyWith(tertiaryContainer: color),
    SchemeRole.onTertiaryContainer => scheme.copyWith(
      onTertiaryContainer: color,
    ),
    SchemeRole.tertiaryFixed => scheme.copyWith(tertiaryFixed: color),
    SchemeRole.tertiaryFixedDim => scheme.copyWith(tertiaryFixedDim: color),
    SchemeRole.onTertiaryFixed => scheme.copyWith(onTertiaryFixed: color),
    SchemeRole.onTertiaryFixedVariant => scheme.copyWith(
      onTertiaryFixedVariant: color,
    ),
    SchemeRole.error => scheme.copyWith(error: color),
    SchemeRole.onError => scheme.copyWith(onError: color),
    SchemeRole.errorContainer => scheme.copyWith(errorContainer: color),
    SchemeRole.onErrorContainer => scheme.copyWith(onErrorContainer: color),
    SchemeRole.surface => scheme.copyWith(surface: color),
    SchemeRole.onSurface => scheme.copyWith(onSurface: color),
    SchemeRole.surfaceDim => scheme.copyWith(surfaceDim: color),
    SchemeRole.surfaceBright => scheme.copyWith(surfaceBright: color),
    SchemeRole.surfaceContainerLowest => scheme.copyWith(
      surfaceContainerLowest: color,
    ),
    SchemeRole.surfaceContainerLow => scheme.copyWith(
      surfaceContainerLow: color,
    ),
    SchemeRole.surfaceContainer => scheme.copyWith(surfaceContainer: color),
    SchemeRole.surfaceContainerHigh => scheme.copyWith(
      surfaceContainerHigh: color,
    ),
    SchemeRole.surfaceContainerHighest => scheme.copyWith(
      surfaceContainerHighest: color,
    ),
    SchemeRole.onSurfaceVariant => scheme.copyWith(onSurfaceVariant: color),
    SchemeRole.outline => scheme.copyWith(outline: color),
    SchemeRole.outlineVariant => scheme.copyWith(outlineVariant: color),
    SchemeRole.shadow => scheme.copyWith(shadow: color),
    SchemeRole.scrim => scheme.copyWith(scrim: color),
    SchemeRole.inverseSurface => scheme.copyWith(inverseSurface: color),
    SchemeRole.onInverseSurface => scheme.copyWith(onInverseSurface: color),
    SchemeRole.inversePrimary => scheme.copyWith(inversePrimary: color),
    SchemeRole.surfaceTint => scheme.copyWith(surfaceTint: color),
  };
}

/// Stile eines `TextTheme`, die ein Design-System exakt vorgeben kann.
enum TextRole {
  displayLarge,
  displayMedium,
  displaySmall,
  headlineLarge,
  headlineMedium,
  headlineSmall,
  titleLarge,
  titleMedium,
  titleSmall,
  bodyLarge,
  bodyMedium,
  bodySmall,
  labelLarge,
  labelMedium,
  labelSmall;

  TextStyle? styleIn(TextTheme theme) => switch (this) {
    TextRole.displayLarge => theme.displayLarge,
    TextRole.displayMedium => theme.displayMedium,
    TextRole.displaySmall => theme.displaySmall,
    TextRole.headlineLarge => theme.headlineLarge,
    TextRole.headlineMedium => theme.headlineMedium,
    TextRole.headlineSmall => theme.headlineSmall,
    TextRole.titleLarge => theme.titleLarge,
    TextRole.titleMedium => theme.titleMedium,
    TextRole.titleSmall => theme.titleSmall,
    TextRole.bodyLarge => theme.bodyLarge,
    TextRole.bodyMedium => theme.bodyMedium,
    TextRole.bodySmall => theme.bodySmall,
    TextRole.labelLarge => theme.labelLarge,
    TextRole.labelMedium => theme.labelMedium,
    TextRole.labelSmall => theme.labelSmall,
  };

  /// Legt [style] über den vorhandenen Stil; nicht gesetzte Felder bleiben.
  TextTheme applyTo(TextTheme theme, TextStyle style) {
    final merged = styleIn(theme)?.merge(style) ?? style;
    return switch (this) {
      TextRole.displayLarge => theme.copyWith(displayLarge: merged),
      TextRole.displayMedium => theme.copyWith(displayMedium: merged),
      TextRole.displaySmall => theme.copyWith(displaySmall: merged),
      TextRole.headlineLarge => theme.copyWith(headlineLarge: merged),
      TextRole.headlineMedium => theme.copyWith(headlineMedium: merged),
      TextRole.headlineSmall => theme.copyWith(headlineSmall: merged),
      TextRole.titleLarge => theme.copyWith(titleLarge: merged),
      TextRole.titleMedium => theme.copyWith(titleMedium: merged),
      TextRole.titleSmall => theme.copyWith(titleSmall: merged),
      TextRole.bodyLarge => theme.copyWith(bodyLarge: merged),
      TextRole.bodyMedium => theme.copyWith(bodyMedium: merged),
      TextRole.bodySmall => theme.copyWith(bodySmall: merged),
      TextRole.labelLarge => theme.copyWith(labelLarge: merged),
      TextRole.labelMedium => theme.copyWith(labelMedium: merged),
      TextRole.labelSmall => theme.copyWith(labelSmall: merged),
    };
  }
}

/// Beschreibt ein Design vollständig; `AppTheme.fromSpec` baut daraus das
/// `ThemeData`.
class ThemeSpec {
  const ThemeSpec({
    required this.seed,
    this.primary,
    this.secondary,
    this.tertiary,
    this.surface,
    this.error,
    this.contrast = ThemeContrast.normal,
    this.radius = 0.5,
    this.density = 0.5,
    this.buttonPadding = 0.5,
    this.inputPadding = 0.5,
    this.listPadding = 0.5,
    this.textScale = 1.0,
    this.shadows = false,
    this.lightRoles = const {},
    this.darkRoles = const {},
    this.lightExtras = const {},
    this.darkExtras = const {},
    this.textStyles = const {},
  });

  // Tolerant gegenüber älteren gespeicherten Formen (Enum-Namen für Ecken und
  // Dichte, `accent` statt `secondary`, `variant`), damit vorhandene Designs
  // nach einem Update lesbar bleiben.
  factory ThemeSpec.fromJson(Map<String, Object?> json) {
    return ThemeSpec(
      seed: Color(json['seed'] as int),
      primary: _color(json['primary']),
      secondary: _color(json['secondary'] ?? json['accent']),
      tertiary: _color(json['tertiary']),
      surface: _color(json['surface']),
      error: _color(json['error']),
      contrast: _enumFromJson(
        ThemeContrast.values,
        json['contrast'],
        standard.contrast,
      ),
      radius: _slider(json['radius'], _legacyRadius, standard.radius),
      density: _slider(json['density'], _legacyDensity, standard.density),
      buttonPadding: _number(json['buttonPadding'], standard.buttonPadding),
      inputPadding: _number(json['inputPadding'], standard.inputPadding),
      listPadding: _number(json['listPadding'], standard.listPadding),
      textScale: _number(json['textScale'], standard.textScale),
      shadows: json['shadows'] as bool? ?? standard.shadows,
      lightRoles: _roles(json['lightRoles']),
      darkRoles: _roles(json['darkRoles']),
      lightExtras: _extras(json['lightExtras']),
      darkExtras: _extras(json['darkExtras']),
      textStyles: _textStyles(json['textStyles']),
    );
  }

  static const standard = ThemeSpec(seed: AppTheme.seedColor);

  static const _legacyRadius = {
    'square': 0.0,
    'small': 0.25,
    'medium': 0.5,
    'large': 0.8,
  };
  static const _legacyDensity = {
    'compact': 0.25,
    'standard': 0.5,
    'comfortable': 0.75,
  };

  final Color seed;
  final Color? primary;
  final Color? secondary;
  final Color? tertiary;
  final Color? surface;
  final Color? error;
  final ThemeContrast contrast;
  final double radius;
  final double density;
  final double buttonPadding;
  final double inputPadding;
  final double listPadding;
  final double textScale;
  final bool shadows;
  final Map<SchemeRole, Color> lightRoles;
  final Map<SchemeRole, Color> darkRoles;
  final Map<String, Color> lightExtras;
  final Map<String, Color> darkExtras;
  final Map<TextRole, TextStyle> textStyles;

  Map<SchemeRole, Color> rolesFor(Brightness brightness) =>
      brightness == Brightness.light ? lightRoles : darkRoles;

  Map<String, Color> extrasFor(Brightness brightness) =>
      brightness == Brightness.light ? lightExtras : darkExtras;

  Color? colorFor(ThemeColorRole role) => switch (role) {
    ThemeColorRole.primary => primary,
    ThemeColorRole.secondary => secondary,
    ThemeColorRole.tertiary => tertiary,
    ThemeColorRole.surface => surface,
    ThemeColorRole.error => error,
  };

  Map<String, Object?> toJson() => {
    'seed': seed.toARGB32(),
    'primary': primary?.toARGB32(),
    'secondary': secondary?.toARGB32(),
    'tertiary': tertiary?.toARGB32(),
    'surface': surface?.toARGB32(),
    'error': error?.toARGB32(),
    'contrast': contrast.name,
    'radius': radius,
    'density': density,
    'buttonPadding': buttonPadding,
    'inputPadding': inputPadding,
    'listPadding': listPadding,
    'textScale': textScale,
    'shadows': shadows,
    'lightRoles': _rolesToJson(lightRoles),
    'darkRoles': _rolesToJson(darkRoles),
    'lightExtras': {
      for (final MapEntry(:key, :value) in lightExtras.entries)
        key: value.toARGB32(),
    },
    'darkExtras': {
      for (final MapEntry(:key, :value) in darkExtras.entries)
        key: value.toARGB32(),
    },
    'textStyles': {
      for (final MapEntry(:key, :value) in textStyles.entries)
        key.name: _textStyleToJson(value),
    },
  };

  ThemeSpec copyWith({
    Color? seed,
    Color? primary,
    Color? secondary,
    Color? tertiary,
    Color? surface,
    Color? error,
    Set<ThemeColorRole> clear = const {},
    ThemeContrast? contrast,
    double? radius,
    double? density,
    double? buttonPadding,
    double? inputPadding,
    double? listPadding,
    double? textScale,
    bool? shadows,
    Map<SchemeRole, Color>? lightRoles,
    Map<SchemeRole, Color>? darkRoles,
    Map<String, Color>? lightExtras,
    Map<String, Color>? darkExtras,
    Map<TextRole, TextStyle>? textStyles,
  }) {
    Color? keep(ThemeColorRole role, Color? next) =>
        clear.contains(role) ? null : next ?? colorFor(role);
    return ThemeSpec(
      seed: seed ?? this.seed,
      primary: keep(ThemeColorRole.primary, primary),
      secondary: keep(ThemeColorRole.secondary, secondary),
      tertiary: keep(ThemeColorRole.tertiary, tertiary),
      surface: keep(ThemeColorRole.surface, surface),
      error: keep(ThemeColorRole.error, error),
      contrast: contrast ?? this.contrast,
      radius: radius ?? this.radius,
      density: density ?? this.density,
      buttonPadding: buttonPadding ?? this.buttonPadding,
      inputPadding: inputPadding ?? this.inputPadding,
      listPadding: listPadding ?? this.listPadding,
      textScale: textScale ?? this.textScale,
      shadows: shadows ?? this.shadows,
      lightRoles: lightRoles ?? this.lightRoles,
      darkRoles: darkRoles ?? this.darkRoles,
      lightExtras: lightExtras ?? this.lightExtras,
      darkExtras: darkExtras ?? this.darkExtras,
      textStyles: textStyles ?? this.textStyles,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ThemeSpec &&
      other.seed == seed &&
      other.primary == primary &&
      other.secondary == secondary &&
      other.tertiary == tertiary &&
      other.surface == surface &&
      other.error == error &&
      other.contrast == contrast &&
      other.radius == radius &&
      other.density == density &&
      other.buttonPadding == buttonPadding &&
      other.inputPadding == inputPadding &&
      other.listPadding == listPadding &&
      other.textScale == textScale &&
      other.shadows == shadows &&
      mapEquals(other.lightRoles, lightRoles) &&
      mapEquals(other.darkRoles, darkRoles) &&
      mapEquals(other.lightExtras, lightExtras) &&
      mapEquals(other.darkExtras, darkExtras) &&
      mapEquals(other.textStyles, textStyles);

  @override
  int get hashCode => Object.hash(
    seed,
    primary,
    secondary,
    tertiary,
    surface,
    error,
    contrast,
    radius,
    density,
    buttonPadding,
    inputPadding,
    listPadding,
    textScale,
    shadows,
    _mapHash(lightRoles),
    _mapHash(darkRoles),
    _mapHash(lightExtras),
    _mapHash(darkExtras),
    _mapHash(textStyles),
  );

  static Map<String, int> _rolesToJson(Map<SchemeRole, Color> roles) => {
    for (final MapEntry(:key, :value) in roles.entries)
      key.name: value.toARGB32(),
  };

  // Unbekannte Namen werden übersprungen, damit ein Design aus einer neueren
  // Version mit zusätzlichen Rollen trotzdem lesbar bleibt.
  static Map<SchemeRole, Color> _roles(Object? raw) {
    if (raw is! Map) return const {};
    final byName = SchemeRole.values.asNameMap();
    final roles = <SchemeRole, Color>{};
    for (final MapEntry(:key, :value) in raw.entries) {
      final role = byName[key];
      if (role != null && value is int) roles[role] = Color(value);
    }
    return roles;
  }

  static Map<String, Color> _extras(Object? raw) {
    if (raw is! Map) return const {};
    return {
      for (final MapEntry(:key, :value) in raw.entries)
        if (key is String && value is int) key: Color(value),
    };
  }

  // Nur die Felder, die ein DS-Textstil-Token trägt; Farbe kommt aus dem
  // `ColorScheme`.
  static Map<String, Object> _textStyleToJson(TextStyle style) => {
    'fontFamily': ?style.fontFamily,
    'fontSize': ?style.fontSize,
    'fontWeight': ?style.fontWeight?.value,
    'height': ?style.height,
    'letterSpacing': ?style.letterSpacing,
  };

  // Unbekannte Rollen werden übersprungen, wie bei `_roles`.
  static Map<TextRole, TextStyle> _textStyles(Object? raw) {
    if (raw is! Map) return const {};
    final byName = TextRole.values.asNameMap();
    final styles = <TextRole, TextStyle>{};
    for (final MapEntry(:key, :value) in raw.entries) {
      final role = byName[key];
      if (role == null || value is! Map) continue;
      final weight = value['fontWeight'];
      styles[role] = TextStyle(
        fontFamily: value['fontFamily'] as String?,
        fontSize: (value['fontSize'] as num?)?.toDouble(),
        fontWeight: weight is int ? FontWeight(weight) : null,
        height: (value['height'] as num?)?.toDouble(),
        letterSpacing: (value['letterSpacing'] as num?)?.toDouble(),
      );
    }
    return styles;
  }

  static int _mapHash(Map<Object, Object> map) => Object.hashAllUnordered(
    map.entries.map((entry) => Object.hash(entry.key, entry.value)),
  );

  static Color? _color(Object? raw) => raw is int ? Color(raw) : null;

  static double _number(Object? raw, double fallback) =>
      raw is num ? raw.toDouble() : fallback;

  static double _slider(
    Object? raw,
    Map<String, double> legacyNames,
    double fallback,
  ) => raw is String ? legacyNames[raw] ?? fallback : _number(raw, fallback);

  static T _enumFromJson<T extends Enum>(
    List<T> values,
    Object? raw,
    T fallback,
  ) {
    if (raw is! String) return fallback;
    return values.asNameMap()[raw] ?? fallback;
  }
}
