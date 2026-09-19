import 'dart:ui';

import 'app_theme.dart';

/// Faktor auf `AppRadius.*`, damit alle Ecken im Theme gemeinsam skalieren.
enum ThemeRadius {
  square(0),
  small(0.5),
  medium(1),
  large(1.6);

  const ThemeRadius(this.factor);

  final double factor;
}

/// Entspricht `DynamicSchemeVariant`; eigener Name, damit `domain` und
/// gespeicherte JSON-Daten nicht an Flutter-Enum-Namen hängen.
enum ThemeVariant { classic, vibrant, expressive, neutral, monochrome }

/// `contrastLevel` für `ColorScheme.fromSeed` (0 = normal, 1 = maximal).
enum ThemeContrast {
  normal(0),
  medium(0.5),
  high(1);

  const ThemeContrast(this.level);

  final double level;
}

/// Entspricht `VisualDensity.compact/standard/comfortable`.
enum ThemeDensity { compact, standard, comfortable }

/// Beschreibt ein Design vollständig; `AppTheme.fromSpec` baut daraus das
/// `ThemeData`.
class ThemeSpec {
  const ThemeSpec({
    required this.seed,
    this.accent,
    this.radius = ThemeRadius.medium,
    this.variant = ThemeVariant.classic,
    this.contrast = ThemeContrast.normal,
    this.density = ThemeDensity.standard,
  });

  // Unbekannte Enum-Namen (z. B. aus einer neueren App-Version) fallen auf
  // den Standard zurück, statt gespeicherte Designs unlesbar zu machen.
  factory ThemeSpec.fromJson(Map<String, Object?> json) {
    final accent = json['accent'] as int?;
    return ThemeSpec(
      seed: Color(json['seed'] as int),
      accent: accent == null ? null : Color(accent),
      radius: _enumFromJson(
        ThemeRadius.values,
        json['radius'],
        standard.radius,
      ),
      variant: _enumFromJson(
        ThemeVariant.values,
        json['variant'],
        standard.variant,
      ),
      contrast: _enumFromJson(
        ThemeContrast.values,
        json['contrast'],
        standard.contrast,
      ),
      density: _enumFromJson(
        ThemeDensity.values,
        json['density'],
        standard.density,
      ),
    );
  }

  static const standard = ThemeSpec(seed: AppTheme.seedColor);

  final Color seed;
  final Color? accent;
  final ThemeRadius radius;
  final ThemeVariant variant;
  final ThemeContrast contrast;
  final ThemeDensity density;

  Map<String, Object?> toJson() => {
    'seed': seed.toARGB32(),
    'accent': accent?.toARGB32(),
    'radius': radius.name,
    'variant': variant.name,
    'contrast': contrast.name,
    'density': density.name,
  };

  ThemeSpec copyWith({
    Color? seed,
    Color? accent,
    bool clearAccent = false,
    ThemeRadius? radius,
    ThemeVariant? variant,
    ThemeContrast? contrast,
    ThemeDensity? density,
  }) => ThemeSpec(
    seed: seed ?? this.seed,
    accent: clearAccent ? null : accent ?? this.accent,
    radius: radius ?? this.radius,
    variant: variant ?? this.variant,
    contrast: contrast ?? this.contrast,
    density: density ?? this.density,
  );

  @override
  bool operator ==(Object other) =>
      other is ThemeSpec &&
      other.seed == seed &&
      other.accent == accent &&
      other.radius == radius &&
      other.variant == variant &&
      other.contrast == contrast &&
      other.density == density;

  @override
  int get hashCode =>
      Object.hash(seed, accent, radius, variant, contrast, density);

  static T _enumFromJson<T extends Enum>(
    List<T> values,
    Object? raw,
    T fallback,
  ) {
    if (raw is! String) return fallback;
    return values.asNameMap()[raw] ?? fallback;
  }
}
