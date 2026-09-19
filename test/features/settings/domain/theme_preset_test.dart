import 'dart:ui';

import 'package:flutter_template/features/settings/domain/theme_preset.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ThemePreset überlebt toJson/fromJson', () {
    const preset = ThemePreset(
      id: 'abc',
      name: 'Ozean',
      seed: Color(0xFF1976D2),
    );

    final restored = ThemePreset.fromJson(preset.toJson());

    expect(restored.id, preset.id);
    expect(restored.name, preset.name);
    expect(restored.seed.toARGB32(), preset.seed.toARGB32());
  });

  test('Standard-Preset ist als solches erkennbar', () {
    const standard = ThemePreset(
      id: ThemePreset.defaultId,
      name: 'Standard',
      seed: Color(0xFF3F51B5),
    );
    const eigenes = ThemePreset(
      id: 'abc',
      name: 'Ozean',
      seed: Color(0xFF1976D2),
    );

    expect(standard.isDefault, isTrue);
    expect(eigenes.isDefault, isFalse);
  });
}
