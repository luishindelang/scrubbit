import 'package:flutter/material.dart';
import 'package:flutter_template/core/theme/theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('light und dark haben die richtige Helligkeit', () {
    expect(AppTheme.light.brightness, Brightness.light);
    expect(AppTheme.dark.brightness, Brightness.dark);
  });

  test('beide Themes nutzen Material 3', () {
    expect(AppTheme.light.useMaterial3, isTrue);
    expect(AppTheme.dark.useMaterial3, isTrue);
  });

  test('Knöpfe haben einheitliche Höhe und Radius', () {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      final styles = [
        theme.filledButtonTheme.style,
        theme.elevatedButtonTheme.style,
        theme.outlinedButtonTheme.style,
      ];
      for (final style in styles) {
        final size = style!.minimumSize!.resolve({});
        expect(size!.height, AppTheme.controlHeight);
        final shape = style.shape!.resolve({}) as RoundedRectangleBorder;
        expect(shape.borderRadius, BorderRadius.circular(AppRadius.md));
      }
    }
  });

  test('Container-Widgets sind flach und abgerundet', () {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      expect(theme.cardTheme.elevation, 0);
      expect(theme.dialogTheme.elevation, 0);
      expect(theme.bottomSheetTheme.showDragHandle, isTrue);
      expect(theme.snackBarTheme.behavior, SnackBarBehavior.floating);
      expect(theme.inputDecorationTheme.filled, isTrue);
    }
  });

  test('fromSeed baut Theme aus der Seed-Farbe', () {
    final light = AppTheme.fromSeed(Colors.red, Brightness.light);
    final dark = AppTheme.fromSeed(Colors.red, Brightness.dark);

    expect(
      light.colorScheme.primary,
      isNot(AppTheme.light.colorScheme.primary),
    );
    expect(light.brightness, Brightness.light);
    expect(dark.brightness, Brightness.dark);
  });
}
