import 'dart:ui';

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
      other.shadows == shadows;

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
