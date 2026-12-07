import 'package:flutter/material.dart';

import 'package:scrubbit/core/theme/theme.dart';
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
    expect(restored.shadows, ThemeSpec.standard.shadows);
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
  test('ThemeSpec mit Extras und Textstilen überlebt toJson/fromJson', () {
    const spec = ThemeSpec(
      seed: Color(0xFF1976D2),
      lightExtras: {'success': Color(0xFF1B873F)},
      darkExtras: {'success': Color(0xFF7DD99A), 'info': Color(0xFF123456)},
      textStyles: {
        TextRole.titleLarge: TextStyle(
          fontFamily: 'Inter',
          fontSize: 22,
          fontWeight: FontWeight.w700,
          height: 1.3,
          letterSpacing: 0.1,
        ),
        TextRole.bodySmall: TextStyle(fontSize: 12),
      },
    );

    final restored = ThemeSpec.fromJson(spec.toJson());

    expect(restored, spec);
    expect(restored.lightExtras, spec.lightExtras);
    expect(restored.darkExtras, spec.darkExtras);
    expect(restored.textStyles, spec.textStyles);
  });

  test('ThemeSpec.toJson schreibt Extras als Name auf ARGB-Wert', () {
    const spec = ThemeSpec(
      seed: Color(0xFF1976D2),
      lightExtras: {'success': Color(0xFF1B873F)},
      textStyles: {
        TextRole.labelSmall: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      },
    );

    final json = spec.toJson();

    expect(json['lightExtras'], {'success': 0xFF1B873F});
    expect(json['darkExtras'], <String, int>{});
    expect(json['textStyles'], {
      'labelSmall': {'fontSize': 11.0, 'fontWeight': 500},
    });
  });

  test('ThemeSpec.fromJson ohne Extras und Textstile ergibt leere Maps', () {
    final restored = ThemeSpec.fromJson({
      'seed': const Color(0xFF1976D2).toARGB32(),
    });

    expect(restored.lightExtras, isEmpty);
    expect(restored.darkExtras, isEmpty);
    expect(restored.textStyles, isEmpty);
  });

  test('ThemeSpec.fromJson überspringt unbekannte Textrollen', () {
    final restored = ThemeSpec.fromJson({
      'seed': const Color(0xFF1976D2).toARGB32(),
      'textStyles': {
        'gibtsNicht': {'fontSize': 10},
        'titleSmall': {'fontSize': 14},
      },
    });

    expect(restored.textStyles, {
      TextRole.titleSmall: const TextStyle(fontSize: 14),
    });
  });

  test('copyWith behält Extras und Textstile und ersetzt sie bei Angabe', () {
    const spec = ThemeSpec(
      seed: Color(0xFF1976D2),
      lightExtras: {'success': Color(0xFF000001)},
      darkExtras: {'success': Color(0xFF000002)},
      textStyles: {TextRole.bodyLarge: TextStyle(fontSize: 16)},
    );

    final kept = spec.copyWith(radius: 0.8);
    final replaced = spec.copyWith(
      lightExtras: {'info': const Color(0xFF000003)},
      darkExtras: {'info': const Color(0xFF000004)},
      textStyles: {TextRole.bodyLarge: const TextStyle(fontSize: 18)},
    );

    expect(kept.lightExtras, spec.lightExtras);
    expect(kept.darkExtras, spec.darkExtras);
    expect(kept.textStyles, spec.textStyles);
    expect(replaced.lightExtras, {'info': const Color(0xFF000003)});
    expect(replaced.darkExtras, {'info': const Color(0xFF000004)});
    expect(replaced.textStyles, {
      TextRole.bodyLarge: const TextStyle(fontSize: 18),
    });
  });

  test('Specs mit verschiedenen Extras oder Textstilen sind ungleich', () {
    const base = ThemeSpec(seed: Color(0xFF1976D2));
    const light = ThemeSpec(
      seed: Color(0xFF1976D2),
      lightExtras: {'success': Color(0xFF000001)},
    );
    const dark = ThemeSpec(
      seed: Color(0xFF1976D2),
      darkExtras: {'success': Color(0xFF000001)},
    );
    const text = ThemeSpec(
      seed: Color(0xFF1976D2),
      textStyles: {TextRole.bodyLarge: TextStyle(fontSize: 16)},
    );

    expect(light, isNot(base));
    expect(dark, isNot(base));
    expect(light, isNot(dark));
    expect(text, isNot(base));
    expect(
      text,
      const ThemeSpec(
        seed: Color(0xFF1976D2),
        textStyles: {TextRole.bodyLarge: TextStyle(fontSize: 16)},
      ),
    );
  });

  test('extrasFor liefert die Extras der Helligkeit', () {
    const spec = ThemeSpec(
      seed: Color(0xFF1976D2),
      lightExtras: {'success': Color(0xFF000001)},
      darkExtras: {'success': Color(0xFF000002)},
    );

    expect(spec.extrasFor(Brightness.light), spec.lightExtras);
    expect(spec.extrasFor(Brightness.dark), spec.darkExtras);
  });

  test('TextRole.applyTo setzt genau die eigene Rolle', () {
    const style = TextStyle(fontSize: 99);
    final base = Typography.englishLike2021;

    for (final role in TextRole.values) {
      final result = role.applyTo(base, style);
      for (final other in TextRole.values) {
        expect(
          other.styleIn(result)?.fontSize,
          other == role ? 99 : other.styleIn(base)?.fontSize,
          reason: '${role.name} -> ${other.name}',
        );
      }
    }
  });
}
