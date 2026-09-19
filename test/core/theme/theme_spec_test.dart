import 'dart:ui';

import 'package:flutter_template/core/theme/theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ThemeSpec überlebt toJson/fromJson', () {
    const spec = ThemeSpec(
      seed: Color(0xFF1976D2),
      accent: Color(0xFFD32F2F),
      radius: ThemeRadius.large,
      variant: ThemeVariant.vibrant,
      contrast: ThemeContrast.high,
      density: ThemeDensity.compact,
    );

    final restored = ThemeSpec.fromJson(spec.toJson());

    expect(restored, spec);
  });

  test('ThemeSpec.fromJson nutzt Standardwerte für fehlende Felder', () {
    final restored = ThemeSpec.fromJson({
      'seed': const Color(0xFF1976D2).toARGB32(),
    });

    expect(restored.seed.toARGB32(), const Color(0xFF1976D2).toARGB32());
    expect(restored.accent, isNull);
    expect(restored.radius, ThemeRadius.medium);
    expect(restored.variant, ThemeVariant.classic);
    expect(restored.contrast, ThemeContrast.normal);
    expect(restored.density, ThemeDensity.standard);
  });

  test('copyWith mit clearAccent entfernt die Akzentfarbe', () {
    const spec = ThemeSpec(seed: Color(0xFF1976D2), accent: Color(0xFFD32F2F));

    final cleared = spec.copyWith(clearAccent: true);

    expect(cleared.accent, isNull);
  });
}
