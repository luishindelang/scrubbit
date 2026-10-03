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

  test('ThemeSpec mit hellen und dunklen Rollen überlebt toJson/fromJson', () {
    const spec = ThemeSpec(
      seed: Color(0xFF1976D2),
      lightRoles: {
        SchemeRole.primary: Color(0xFFD32F2F),
        SchemeRole.surfaceContainerHighest: Color(0xFFEEEEEE),
      },
      darkRoles: {
        SchemeRole.primary: Color(0xFF388E3C),
        SchemeRole.scrim: Color(0xFF123456),
      },
    );

    final restored = ThemeSpec.fromJson(spec.toJson());

    expect(restored, spec);
    expect(restored.lightRoles, spec.lightRoles);
    expect(restored.darkRoles, spec.darkRoles);
  });

  test('ThemeSpec.toJson schreibt Rollen als Enum-Name auf ARGB-Wert', () {
    const spec = ThemeSpec(
      seed: Color(0xFF1976D2),
      lightRoles: {SchemeRole.primary: Color(0xFFD32F2F)},
      darkRoles: {SchemeRole.onPrimary: Color(0xFF388E3C)},
    );

    final json = spec.toJson();

    expect(json['lightRoles'], {'primary': 0xFFD32F2F});
    expect(json['darkRoles'], {'onPrimary': 0xFF388E3C});
  });

  test('ThemeSpec.fromJson ohne Rollen ergibt leere Rollen', () {
    final restored = ThemeSpec.fromJson({
      'seed': const Color(0xFF1976D2).toARGB32(),
    });

    expect(restored.lightRoles, isEmpty);
    expect(restored.darkRoles, isEmpty);
  });

  test('ThemeSpec.fromJson überspringt unbekannte Rollennamen', () {
    final restored = ThemeSpec.fromJson({
      'seed': const Color(0xFF1976D2).toARGB32(),
      'lightRoles': {
        'gibtsNicht': const Color(0xFF000000).toARGB32(),
        'primary': const Color(0xFFD32F2F).toARGB32(),
      },
    });

    expect(restored.lightRoles, {SchemeRole.primary: const Color(0xFFD32F2F)});
  });

  test('copyWith behält Rollen und ersetzt sie bei Angabe', () {
    const spec = ThemeSpec(
      seed: Color(0xFF1976D2),
      lightRoles: {SchemeRole.primary: Color(0xFFD32F2F)},
      darkRoles: {SchemeRole.primary: Color(0xFF388E3C)},
    );

    final kept = spec.copyWith(radius: 0.8);
    final replaced = spec.copyWith(
      lightRoles: {SchemeRole.secondary: const Color(0xFF000001)},
      darkRoles: {SchemeRole.secondary: const Color(0xFF000002)},
    );

    expect(kept.lightRoles, spec.lightRoles);
    expect(kept.darkRoles, spec.darkRoles);
    expect(replaced.lightRoles, {
      SchemeRole.secondary: const Color(0xFF000001),
    });
    expect(replaced.darkRoles, {SchemeRole.secondary: const Color(0xFF000002)});
  });

  test('Specs mit verschiedenen Rollen sind ungleich', () {
    const base = ThemeSpec(seed: Color(0xFF1976D2));
    const light = ThemeSpec(
      seed: Color(0xFF1976D2),
      lightRoles: {SchemeRole.primary: Color(0xFFD32F2F)},
    );
    const dark = ThemeSpec(
      seed: Color(0xFF1976D2),
      darkRoles: {SchemeRole.primary: Color(0xFFD32F2F)},
    );

    expect(light, isNot(base));
    expect(dark, isNot(base));
    expect(light, isNot(dark));
  });

  test(
    'Specs mit gleichen Rollen sind gleich und haben denselben hashCode',
    () {
      const a = ThemeSpec(
        seed: Color(0xFF1976D2),
        lightRoles: {SchemeRole.primary: Color(0xFFD32F2F)},
      );
      const b = ThemeSpec(
        seed: Color(0xFF1976D2),
        lightRoles: {SchemeRole.primary: Color(0xFFD32F2F)},
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    },
  );

  test('rolesFor liefert die Rollen der Helligkeit', () {
    const spec = ThemeSpec(
      seed: Color(0xFF1976D2),
      lightRoles: {SchemeRole.primary: Color(0xFFD32F2F)},
      darkRoles: {SchemeRole.primary: Color(0xFF388E3C)},
    );

    expect(spec.rolesFor(Brightness.light), spec.lightRoles);
    expect(spec.rolesFor(Brightness.dark), spec.darkRoles);
  });
}
