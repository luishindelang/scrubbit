import 'package:flutter/material.dart';
import 'package:scrubbit/core/theme/theme.dart';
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
        expect(shape.borderRadius, BorderRadius.circular(AppRadius.sm));
      }
    }
  });

  test('Container-Widgets haben DS-Schatten und sind abgerundet', () {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      expect(theme.cardTheme.elevation, greaterThan(0));
      expect(theme.dialogTheme.elevation, greaterThan(0));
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

  test('fromSpec skaliert die Ecken mit dem Regler', () {
    final none = AppTheme.fromSpec(
      const ThemeSpec(seed: Colors.red, radius: 0),
      Brightness.light,
    );
    final normal = AppTheme.fromSpec(
      const ThemeSpec(seed: Colors.red, radius: 0.5),
      Brightness.light,
    );
    final pill = AppTheme.fromSpec(
      const ThemeSpec(seed: Colors.red, radius: 1),
      Brightness.light,
    );

    expect(filledButtonShape(none).borderRadius, BorderRadius.circular(0));
    expect(
      filledButtonShape(normal).borderRadius,
      BorderRadius.circular(AppRadius.sm),
    );
    expect(
      filledButtonShape(pill).borderRadius,
      BorderRadius.circular(2 * AppRadius.sm),
    );
  });

  test('fromSpec setzt die Dichte aus dem Regler', () {
    final normal = AppTheme.fromSpec(
      const ThemeSpec(seed: Colors.red, density: 0.5),
      Brightness.light,
    );
    final compact = AppTheme.fromSpec(
      const ThemeSpec(seed: Colors.red, density: 0),
      Brightness.light,
    );

    expect(normal.visualDensity, VisualDensity.standard);
    expect(compact.visualDensity.vertical, -2);
  });

  test('fromSpec nutzt Farb-Overrides', () {
    final theme = AppTheme.fromSpec(
      const ThemeSpec(
        seed: Colors.blue,
        primary: Colors.red,
        secondary: Colors.green,
        tertiary: Colors.orange,
        surface: Colors.yellow,
        error: Colors.purple,
      ),
      Brightness.light,
    );

    expect(theme.colorScheme.primary, Colors.red);
    expect(theme.colorScheme.secondary, Colors.green);
    expect(theme.colorScheme.tertiary, Colors.orange);
    expect(theme.colorScheme.surface, Colors.yellow);
    expect(theme.colorScheme.error, Colors.purple);
  });

  test('Farb-Overrides färben auch die Container-Farben', () {
    final standard = AppTheme.light;

    final primary = AppTheme.fromSpec(
      const ThemeSpec(seed: AppTheme.seedColor, primary: Colors.red),
      Brightness.light,
    );
    final secondary = AppTheme.fromSpec(
      const ThemeSpec(seed: AppTheme.seedColor, secondary: Colors.red),
      Brightness.light,
    );
    final tertiary = AppTheme.fromSpec(
      const ThemeSpec(seed: AppTheme.seedColor, tertiary: Colors.red),
      Brightness.light,
    );
    final error = AppTheme.fromSpec(
      const ThemeSpec(seed: AppTheme.seedColor, error: Colors.red),
      Brightness.light,
    );

    expect(
      primary.colorScheme.primaryContainer,
      isNot(standard.colorScheme.primaryContainer),
    );
    expect(
      secondary.colorScheme.secondaryContainer,
      isNot(standard.colorScheme.secondaryContainer),
    );
    expect(
      tertiary.colorScheme.tertiaryContainer,
      isNot(standard.colorScheme.tertiaryContainer),
    );
    expect(
      error.colorScheme.errorContainer,
      isNot(standard.colorScheme.errorContainer),
    );
  });

  test('fromSpec: Kontrast ändert die Farben', () {
    final normal = AppTheme.fromSpec(
      const ThemeSpec(seed: Colors.red, contrast: ThemeContrast.normal),
      Brightness.light,
    );
    final high = AppTheme.fromSpec(
      const ThemeSpec(seed: Colors.red, contrast: ThemeContrast.high),
      Brightness.light,
    );

    expect(high.colorScheme.primary, isNot(normal.colorScheme.primary));
  });

  test('fromSpec skaliert Knopfhöhe mit buttonPadding', () {
    double heightFor(double buttonPadding) {
      final theme = AppTheme.fromSpec(
        ThemeSpec(seed: Colors.red, buttonPadding: buttonPadding),
        Brightness.light,
      );
      return theme.filledButtonTheme.style!.minimumSize!.resolve({})!.height;
    }

    expect(heightFor(0.5), 48);
    expect(heightFor(1), 60);
    expect(heightFor(0), 36);
  });

  test('fromSpec skaliert Schrift', () {
    final standardSize = AppTheme.light.textTheme.bodyMedium!.fontSize!;
    final theme = AppTheme.fromSpec(
      ThemeSpec.standard.copyWith(textScale: 1.2),
      Brightness.light,
    );

    expect(theme.textTheme.bodyMedium!.fontSize, 1.2 * standardSize);
  });

  test('fromSpec: Schatten schalten Elevation ein', () {
    final withShadows = AppTheme.fromSpec(
      const ThemeSpec(seed: Colors.red, shadows: true),
      Brightness.light,
    );
    final withoutShadows = AppTheme.fromSpec(
      const ThemeSpec(seed: Colors.red, shadows: false),
      Brightness.light,
    );

    expect(withShadows.cardTheme.elevation, greaterThan(0));
    expect(withoutShadows.cardTheme.elevation, 0);
  });

  test('Schatten wirken auch auf Knöpfe und Navigation', () {
    final withShadows = AppTheme.fromSpec(
      const ThemeSpec(seed: AppTheme.seedColor, shadows: true),
      Brightness.light,
    );
    final withoutShadows = AppTheme.fromSpec(
      const ThemeSpec(seed: AppTheme.seedColor, shadows: false),
      Brightness.light,
    );

    expect(
      withShadows.elevatedButtonTheme.style!.elevation!.resolve({}),
      greaterThan(0),
    );
    expect(withShadows.navigationBarTheme.elevation, greaterThan(0));
    expect(withShadows.cardTheme.elevation, greaterThanOrEqualTo(2));

    expect(withoutShadows.elevatedButtonTheme.style!.elevation!.resolve({}), 0);
    expect(withoutShadows.navigationBarTheme.elevation, 0);
    expect(withoutShadows.cardTheme.elevation, 0);
  });

  test('buttonPadding skaliert auch den SegmentedButton', () {
    double heightFor(double buttonPadding) {
      final theme = AppTheme.fromSpec(
        ThemeSpec(seed: Colors.red, buttonPadding: buttonPadding),
        Brightness.light,
      );
      return theme.segmentedButtonTheme.style!.minimumSize!.resolve({})!.height;
    }

    expect(heightFor(1), greaterThan(heightFor(0.5)));
    expect(heightFor(0.5), AppTheme.controlHeight - AppSpacing.sm);
  });

  test('listPadding skaliert auch den ExpansionTile', () {
    double horizontalPaddingFor(double listPadding) {
      final theme = AppTheme.fromSpec(
        ThemeSpec(seed: Colors.red, listPadding: listPadding),
        Brightness.light,
      );
      return (theme.expansionTileTheme.tilePadding as EdgeInsets).horizontal;
    }

    expect(horizontalPaddingFor(1), greaterThan(horizontalPaddingFor(0.5)));
    expect(horizontalPaddingFor(0.5), 2 * AppSpacing.md);
  });

  test('FAB ist der Teal-Knopf aus dem DS', () {
    expect(
      AppTheme.light.floatingActionButtonTheme.backgroundColor,
      AppTheme.light.colorScheme.primary,
    );
    expect(
      AppTheme.light.floatingActionButtonTheme.foregroundColor,
      AppTheme.light.colorScheme.onPrimary,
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

  test('fromSpec setzt jede SchemeRole exakt', () {
    final colors = {
      for (final role in SchemeRole.values)
        role: Color(0xFF000000 + (role.index + 1) * 0x010203),
    };

    final theme = AppTheme.fromSpec(
      ThemeSpec(seed: Colors.red, lightRoles: colors),
      Brightness.light,
    );

    for (final role in SchemeRole.values) {
      expect(
        role.colorIn(theme.colorScheme),
        colors[role],
        reason: 'Rolle ${role.name}',
      );
    }
  });

  test('SchemeRole.applyTo setzt genau die eigene Rolle', () {
    final scheme = AppTheme.light.colorScheme;

    for (final role in SchemeRole.values) {
      final color = Color(0xFF000000 + (role.index + 1) * 0x010203);
      final changed = role.applyTo(scheme, color);

      expect(role.colorIn(changed), color, reason: 'Rolle ${role.name}');
    }
  });

  test('hell und dunkel nutzen ihre eigenen Rollen', () {
    const spec = ThemeSpec(
      seed: Colors.blue,
      lightRoles: {SchemeRole.primary: Colors.red},
      darkRoles: {SchemeRole.primary: Colors.green},
    );

    final light = AppTheme.fromSpec(spec, Brightness.light);
    final dark = AppTheme.fromSpec(spec, Brightness.dark);

    expect(light.colorScheme.primary, Colors.red);
    expect(dark.colorScheme.primary, Colors.green);
  });

  test('Editor-Farbe geht vor DS-Rolle', () {
    final theme = AppTheme.fromSpec(
      const ThemeSpec(
        seed: Colors.blue,
        primary: Colors.green,
        lightRoles: {SchemeRole.primary: Colors.red},
      ),
      Brightness.light,
    );

    expect(theme.colorScheme.primary, Colors.green);
  });

  test('Editor-Fläche geht vor DS-Flächen', () {
    const dsContainer = Color(0xFF654321);

    final theme = AppTheme.fromSpec(
      const ThemeSpec(
        seed: Colors.blue,
        surface: Colors.yellow,
        lightRoles: {
          SchemeRole.surface: Colors.red,
          SchemeRole.surfaceContainerHigh: dsContainer,
        },
      ),
      Brightness.light,
    );

    expect(theme.colorScheme.surface, Colors.yellow);
    expect(theme.colorScheme.surfaceContainerHigh, isNot(dsContainer));
  });

  test('DS-Rollen erreichen die Component-Themes', () {
    const fill = Color(0xFF123456);

    final theme = AppTheme.fromSpec(
      const ThemeSpec(
        seed: Colors.blue,
        lightRoles: {SchemeRole.surfaceContainerHigh: fill},
      ),
      Brightness.light,
    );

    expect(theme.inputDecorationTheme.fillColor, fill);
  });

  test('fromSpec hängt die Standard-Extras passend zur Helligkeit an', () {
    const spec = ThemeSpec(seed: Colors.red);

    final light = AppTheme.fromSpec(spec, Brightness.light);
    final dark = AppTheme.fromSpec(spec, Brightness.dark);

    expect(light.extension<ExtraColors>(), ExtraColors.light);
    expect(dark.extension<ExtraColors>(), ExtraColors.dark);
  });

  test('DS-Extras ergänzen und ersetzen die Standard-Extras je Helligkeit', () {
    const spec = ThemeSpec(
      seed: Colors.red,
      lightExtras: {'success': Color(0xFF000001), 'info': Color(0xFF000002)},
      darkExtras: {'info': Color(0xFF000003)},
    );

    final light = AppTheme.fromSpec(spec, Brightness.light);
    final dark = AppTheme.fromSpec(spec, Brightness.dark);

    final lightExtras = light.extension<ExtraColors>()!;
    final darkExtras = dark.extension<ExtraColors>()!;
    expect(lightExtras['success'], const Color(0xFF000001));
    expect(lightExtras['info'], const Color(0xFF000002));
    expect(lightExtras['warning'], ExtraColors.light['warning']);
    expect(darkExtras['info'], const Color(0xFF000003));
    expect(darkExtras['success'], ExtraColors.dark['success']);
  });

  test('DS-Textstile landen im TextTheme', () {
    final theme = AppTheme.fromSpec(
      const ThemeSpec(
        seed: Colors.blue,
        textStyles: {
          TextRole.titleLarge: TextStyle(
            fontFamily: 'Inter',
            fontSize: 30,
            fontWeight: FontWeight.w800,
            height: 1.4,
            letterSpacing: 0.2,
          ),
        },
      ),
      Brightness.light,
    );

    final title = theme.textTheme.titleLarge!;
    expect(title.fontFamily, 'Inter');
    expect(title.fontSize, 30);
    expect(title.fontWeight, FontWeight.w800);
    expect(title.height, 1.4);
    expect(title.letterSpacing, 0.2);
    expect(theme.appBarTheme.titleTextStyle?.fontWeight, FontWeight.w800);
    expect(
      theme.textTheme.bodyLarge?.fontSize,
      AppTheme.fromSpec(
        const ThemeSpec(seed: Colors.blue),
        Brightness.light,
      ).textTheme.bodyLarge?.fontSize,
    );
  });

  test('Schrift-Regler skaliert auch DS-Textstile', () {
    final theme = AppTheme.fromSpec(
      const ThemeSpec(
        seed: Colors.blue,
        textScale: 1.5,
        textStyles: {TextRole.bodyMedium: TextStyle(fontSize: 10)},
      ),
      Brightness.light,
    );

    expect(theme.textTheme.bodyMedium?.fontSize, 15);
  });

  test('Titel nutzen Fredoka, Text Nunito Sans', () {
    expect(AppTheme.fontFamily, 'Nunito Sans');
    expect(AppTheme.light.textTheme.titleLarge?.fontFamily, 'Fredoka');
    expect(AppTheme.light.textTheme.bodyMedium?.fontFamily, 'Nunito Sans');
  });

  test('Barriere von Sheet und Dialog ist scrim', () {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      expect(theme.dialogTheme.barrierColor, theme.colorScheme.scrim);
      expect(theme.bottomSheetTheme.modalBarrierColor, theme.colorScheme.scrim);
    }
  });

  testWidgets('Plus-Knopf (filledTonal) hat secondaryContainer als Fläche', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: IconButton.filledTonal(
            onPressed: () {},
            icon: const Icon(Icons.add),
          ),
        ),
      ),
    );

    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(IconButton),
        matching: find.byType(Material),
      ),
    );
    expect(material.color, AppTheme.light.colorScheme.secondaryContainer);
  });
}
