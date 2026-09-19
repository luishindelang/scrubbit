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

  RoundedRectangleBorder filledButtonShape(ThemeData theme) =>
      theme.filledButtonTheme.style!.shape!.resolve({})
          as RoundedRectangleBorder;

  test('fromSpec skaliert die Ecken', () {
    final square = AppTheme.fromSpec(
      const ThemeSpec(seed: Colors.red, radius: ThemeRadius.square),
      Brightness.light,
    );
    final medium = AppTheme.fromSpec(
      const ThemeSpec(seed: Colors.red, radius: ThemeRadius.medium),
      Brightness.light,
    );
    final large = AppTheme.fromSpec(
      const ThemeSpec(seed: Colors.red, radius: ThemeRadius.large),
      Brightness.light,
    );

    expect(filledButtonShape(square).borderRadius, BorderRadius.circular(0));
    final mediumRadius = filledButtonShape(medium).borderRadius as BorderRadius;
    final largeRadius = filledButtonShape(large).borderRadius as BorderRadius;
    expect(largeRadius.topLeft.x, greaterThan(mediumRadius.topLeft.x));
  });

  test('fromSpec setzt die Dichte', () {
    final theme = AppTheme.fromSpec(
      const ThemeSpec(seed: Colors.red, density: ThemeDensity.compact),
      Brightness.light,
    );

    expect(theme.visualDensity, VisualDensity.compact);
  });

  test('fromSpec: Farbstil und Kontrast ändern die Farben', () {
    final classic = AppTheme.fromSpec(
      const ThemeSpec(seed: Colors.red, variant: ThemeVariant.classic),
      Brightness.light,
    );
    final monochrome = AppTheme.fromSpec(
      const ThemeSpec(seed: Colors.red, variant: ThemeVariant.monochrome),
      Brightness.light,
    );
    final normal = AppTheme.fromSpec(
      const ThemeSpec(seed: Colors.red, contrast: ThemeContrast.normal),
      Brightness.light,
    );
    final high = AppTheme.fromSpec(
      const ThemeSpec(seed: Colors.red, contrast: ThemeContrast.high),
      Brightness.light,
    );

    expect(monochrome.colorScheme.primary, isNot(classic.colorScheme.primary));
    expect(high.colorScheme.primary, isNot(normal.colorScheme.primary));
  });

  test('fromSpec nutzt die Akzentfarbe als Sekundärfarbe', () {
    final withoutAccent = AppTheme.fromSpec(
      const ThemeSpec(seed: Colors.blue),
      Brightness.light,
    );
    final withAccent = AppTheme.fromSpec(
      const ThemeSpec(seed: Colors.blue, accent: Colors.red),
      Brightness.light,
    );

    expect(
      withAccent.colorScheme.secondary,
      isNot(withoutAccent.colorScheme.secondary),
    );
  });

  test('fromSeed entspricht fromSpec mit Standardwerten', () {
    final fromSeed = AppTheme.fromSeed(Colors.red, Brightness.light);
    final fromSpec = AppTheme.fromSpec(
      const ThemeSpec(seed: Colors.red),
      Brightness.light,
    );

    expect(fromSeed.colorScheme.primary, fromSpec.colorScheme.primary);
    expect(filledButtonShape(fromSeed), filledButtonShape(fromSpec));
  });
}
