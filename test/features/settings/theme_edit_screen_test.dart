import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scrubbit/app/router/routes.dart';
import 'package:scrubbit/core/theme/theme.dart';
import 'package:scrubbit/features/settings/application/theme_presets_provider.dart';
import 'package:scrubbit/features/settings/domain/theme_preset.dart';
import 'package:scrubbit/features/settings/presentation/theme_edit_screen.dart';
import 'package:scrubbit/features/settings/presentation/themes_screen.dart';
import 'package:scrubbit/features/settings/presentation/widgets/color_picker_dialog.dart';
import 'package:scrubbit/features/settings/presentation/widgets/theme_preview.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_app.dart';

void main() {
  Finder nameField() => find.widgetWithText(TextField, 'Name');
  Finder hexField() => find.widgetWithText(TextField, 'Hex, z. B. 3F51B5');

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> enterName(WidgetTester tester, String name) async {
    await tester.enterText(nameField(), name);
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) =>
      tapVisible(tester, find.text('Speichern'));

  Future<void> openColorDialog(WidgetTester tester, String label) =>
      tapVisible(tester, find.text(label));

  ThemePreset activeAfterSave(WidgetTester tester) => ProviderScope.containerOf(
    tester.element(find.byType(ThemesScreen)),
  ).read(themePresetsProvider).active;

  testWidgets('Speichern legt das Design an und geht zurück', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.themeEdit.path),
    );
    await tester.pumpAndSettle();

    await enterName(tester, 'Ozean');
    await save(tester);

    expect(find.byType(ThemesScreen), findsOneWidget);
    expect(find.text('Ozean'), findsOneWidget);
    expect(activeAfterSave(tester).name, 'Ozean');
  });

  testWidgets('leerer Name zeigt Fehlermeldung', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.themeEdit.path),
    );
    await tester.pumpAndSettle();

    await save(tester);

    expect(find.text('Bitte einen Namen eingeben.'), findsOneWidget);
    expect(find.byType(ThemeEditScreen), findsOneWidget);
  });

  testWidgets('Farb-Popup übernimmt Hex-Eingabe', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.themeEdit.path),
    );
    await tester.pumpAndSettle();

    await openColorDialog(tester, 'Primär');
    await tester.enterText(hexField(), 'D32F2F');
    await tapVisible(tester, find.text('Übernehmen'));

    await enterName(tester, 'Ozean');
    await save(tester);

    expect(activeAfterSave(tester).spec.primary, const Color(0xFFD32F2F));
  });

  testWidgets('ungültiger Hex-Wert zeigt Fehlermeldung', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.themeEdit.path),
    );
    await tester.pumpAndSettle();

    await openColorDialog(tester, 'Primär');
    await tester.enterText(hexField(), 'ZZZ');
    await tapVisible(tester, find.text('Übernehmen'));

    expect(find.text('Ungültige Farbe.'), findsOneWidget);
    expect(find.text('Übernehmen'), findsOneWidget);
  });

  testWidgets('Zurücksetzen entfernt den Farb-Override', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.themeEdit.path),
    );
    await tester.pumpAndSettle();

    await openColorDialog(tester, 'Primär');
    await tester.enterText(hexField(), 'D32F2F');
    await tapVisible(tester, find.text('Übernehmen'));

    await tapVisible(tester, find.byTooltip('Zurücksetzen'));

    await enterName(tester, 'Ozean');
    await save(tester);

    expect(activeAfterSave(tester).spec.primary, isNull);
  });

  testWidgets('Farbfeld-Tap ändert die Farbe', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.themeEdit.path),
    );
    await tester.pumpAndSettle();

    await openColorDialog(tester, 'Primär');
    final before = tester.widget<TextField>(hexField()).controller!.text;

    final field = find.byType(HsvColorField);
    final corner = tester.getTopRight(field) - const Offset(4, -4);
    await tester.tapAt(corner);
    await tester.pumpAndSettle();

    final after = tester.widget<TextField>(hexField()).controller!.text;
    expect(after, isNot(before));
  });

  testWidgets('Ecken-Regler landet im Design', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.themeEdit.path),
    );
    await tester.pumpAndSettle();

    // Reihenfolge der Slider auf der Seite: Ecken, Dichte, Schriftgröße.
    // Die Feineinstellungs-Slider erscheinen erst nach dem Aufklappen.
    final radiusSlider = find.byType(Slider).at(0);
    await tester.ensureVisible(radiusSlider);
    await tester.pumpAndSettle();
    await tester.drag(radiusSlider, const Offset(-500, 0));
    await tester.pumpAndSettle();

    await enterName(tester, 'Ozean');
    await save(tester);

    expect(activeAfterSave(tester).spec.radius, 0);
  });

  testWidgets('Schatten-Schalter landet im Design', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.themeEdit.path),
    );
    await tester.pumpAndSettle();

    await tapVisible(tester, find.text('Schatten'));

    await enterName(tester, 'Ozean');
    await save(tester);

    expect(activeAfterSave(tester).spec.shadows, !ThemeSpec.standard.shadows);
  });

  testWidgets('Feineinstellungen aufklappen zeigt drei Regler', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.themeEdit.path),
    );
    await tester.pumpAndSettle();

    await tapVisible(tester, find.text('Feineinstellungen'));

    expect(find.text('Knöpfe'), findsOneWidget);
    expect(find.text('Eingabefelder'), findsOneWidget);
    expect(find.text('Listen'), findsOneWidget);
  });

  testWidgets('Vorschau bleibt beim Scrollen sichtbar', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.themeEdit.path),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();

    expect(find.byType(ThemePreview).hitTestable(), findsOneWidget);
  });

  testWidgets('Vorschau-FAB ist rund mit Icon, der Text läuft nicht heraus', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.themeEdit.path),
    );
    await tester.pumpAndSettle();

    final fab = find.descendant(
      of: find.byType(ThemePreview),
      matching: find.byType(FloatingActionButton),
    );
    expect(tester.widget<FloatingActionButton>(fab).isExtended, isFalse);
    expect(find.text('Tertiärer Knopf'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
