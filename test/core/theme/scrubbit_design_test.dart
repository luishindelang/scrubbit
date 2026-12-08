import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/theme/theme.dart';

void main() {
  test('Standard-Design trägt die Rollen des ScrubbIt-DS', () {
    expect(AppTheme.light.colorScheme.primary, const Color(0xFF0B566C));
    expect(AppTheme.dark.colorScheme.surface, const Color(0xFF0F1D21));
  });

  test('Extra-Farben aus dem DS sind gesetzt', () {
    final light = AppTheme.light.extension<ExtraColors>()!;
    final dark = AppTheme.dark.extension<ExtraColors>()!;
    expect(light[ExtraName.star], const Color(0xFFE0A800));
    expect(dark[ExtraName.importantBorder], const Color(0xFFC9B220));
  });

  test('AppTheme.seedColor gleicht dem Seed des ScrubbIt-DS', () {
    expect(AppTheme.seedColor, scrubbitDesign.seed);
  });
}
