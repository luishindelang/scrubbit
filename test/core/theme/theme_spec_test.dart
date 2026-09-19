import 'dart:ui';

import 'package:flutter_template/core/theme/theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ThemeSpec überlebt toJson/fromJson', () {
    const spec = ThemeSpec(
      seed: Color(0xFF1976D2),
      primary: Color(0xFFD32F2F),
      secondary: Color(0xFF388E3C),
      tertiary: Color(0xFFF9A825),
      surface: Color(0xFF6A1B9A),
      error: Color(0xFF000000),
      contrast: ThemeContrast.high,
      radius: 0.8,
      density: 0.25,
      buttonPadding: 0.75,
      inputPadding: 0.25,
      listPadding: 1,
      textScale: 1.2,
      shadows: true,
    );

    final restored = ThemeSpec.fromJson(spec.toJson());

    expect(restored, spec);
  });

  test('ThemeSpec.fromJson nutzt Standardwerte für fehlende Felder', () {
    final restored = ThemeSpec.fromJson({
      'seed': const Color(0xFF1976D2).toARGB32(),
    });

    expect(restored.seed.toARGB32(), const Color(0xFF1976D2).toARGB32());
    expect(restored.primary, isNull);
    expect(restored.secondary, isNull);
    expect(restored.tertiary, isNull);
    expect(restored.surface, isNull);
    expect(restored.error, isNull);
    expect(restored.contrast, ThemeContrast.normal);
    expect(restored.radius, 0.5);
    expect(restored.density, 0.5);
    expect(restored.buttonPadding, 0.5);
    expect(restored.inputPadding, 0.5);
    expect(restored.listPadding, 0.5);
    expect(restored.textScale, 1.0);
    expect(restored.shadows, isFalse);
  });

  test('ThemeSpec.fromJson liest die alte Form', () {
    final restored = ThemeSpec.fromJson({
      'seed': const Color(0xFF1976D2).toARGB32(),
      'accent': const Color(0xFFD32F2F).toARGB32(),
      'radius': 'large',
      'variant': 'vibrant',
      'density': 'compact',
    });

    expect(restored.secondary, const Color(0xFFD32F2F));
    expect(restored.radius, 0.8);
    expect(restored.density, 0.25);
    expect(restored.primary, isNull);
    expect(restored.contrast, ThemeContrast.normal);
  });

  test('copyWith mit clear entfernt einen Farb-Override', () {
    const spec = ThemeSpec(
      seed: Color(0xFF1976D2),
      primary: Color(0xFFD32F2F),
      secondary: Color(0xFF388E3C),
    );

    final cleared = spec.copyWith(clear: {ThemeColorRole.secondary});

    expect(cleared.secondary, isNull);
    expect(cleared.primary, const Color(0xFFD32F2F));
  });
}
