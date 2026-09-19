import 'dart:ui';

import 'package:flutter_template/core/theme/theme.dart';
import 'package:flutter_template/features/settings/domain/theme_preset.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ThemePreset überlebt toJson/fromJson', () {
    const preset = ThemePreset(
      id: 'abc',
      name: 'Ozean',
      spec: ThemeSpec(
        seed: Color(0xFF1976D2),
        accent: Color(0xFFD32F2F),
        radius: ThemeRadius.large,
        variant: ThemeVariant.vibrant,
        contrast: ThemeContrast.high,
        density: ThemeDensity.compact,
      ),
    );

    final restored = ThemePreset.fromJson(preset.toJson());

    expect(restored.id, preset.id);
    expect(restored.name, preset.name);
    expect(restored.spec, preset.spec);
  });

  test('ThemePreset.fromJson liest die alte Form mit nur seed', () {
    final restored = ThemePreset.fromJson({
      'id': 'abc',
      'name': 'Ozean',
      'seed': const Color(0xFF1976D2).toARGB32(),
    });

    expect(restored.id, 'abc');
    expect(restored.name, 'Ozean');
    expect(restored.spec.seed.toARGB32(), const Color(0xFF1976D2).toARGB32());
    expect(restored.spec.radius, ThemeRadius.medium);
    expect(restored.spec.variant, ThemeVariant.classic);
    expect(restored.spec.contrast, ThemeContrast.normal);
    expect(restored.spec.density, ThemeDensity.standard);
    expect(restored.spec.accent, isNull);
  });

  test('Standard-Preset ist als solches erkennbar', () {
    const standard = ThemePreset(
      id: ThemePreset.defaultId,
      name: 'Standard',
      spec: ThemeSpec(seed: Color(0xFF3F51B5)),
    );
    const eigenes = ThemePreset(
      id: 'abc',
      name: 'Ozean',
      spec: ThemeSpec(seed: Color(0xFF1976D2)),
    );

    expect(standard.isDefault, isTrue);
    expect(eigenes.isDefault, isFalse);
  });
}
