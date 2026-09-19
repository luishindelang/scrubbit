import 'package:flutter/material.dart';
import 'package:flutter_template/app/router/routes.dart';
import 'package:flutter_template/features/settings/presentation/themes_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_app.dart';

void main() {
  Future<void> openNewThemeDialog(WidgetTester tester) async {
    await tester.tap(find.text('Neues Design'));
    await tester.pumpAndSettle();
  }

  Future<void> saveDialog(WidgetTester tester) async {
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
  }

  Future<void> createTheme(
    WidgetTester tester, {
    required String name,
    required String hex,
  }) async {
    await openNewThemeDialog(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Name'), name);
    await tester.enterText(
      find.widgetWithText(TextField, 'Hex, z. B. 3F51B5'),
      hex,
    );
    await saveDialog(tester);
  }

  testWidgets('Einstellungen: Tipp auf Designs öffnet Designseite', (
    tester,
  ) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.settings.path),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Designs'));
    await tester.pumpAndSettle();

    expect(find.byType(ThemesScreen), findsOneWidget);
  });

  testWidgets('Tipp auf ein Design färbt die App um', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.themes.path),
    );
    await tester.pumpAndSettle();

    await createTheme(tester, name: 'Ozean', hex: 'D32F2F');

    final primaryAfterCreate = Theme.of(
      tester.element(find.byType(Scaffold).first),
    ).colorScheme.primary;

    await tester.tap(find.text('Standard'));
    await tester.pumpAndSettle();

    final primaryAfterStandard = Theme.of(
      tester.element(find.byType(Scaffold).first),
    ).colorScheme.primary;

    expect(primaryAfterStandard, isNot(primaryAfterCreate));
  });

  testWidgets('Neues Design anlegen erscheint in der Liste', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.themes.path),
    );
    await tester.pumpAndSettle();

    await createTheme(tester, name: 'Ozean', hex: '1976D2');

    expect(find.text('Ozean'), findsOneWidget);
  });

  testWidgets('leerer Name zeigt Fehlermeldung', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.themes.path),
    );
    await tester.pumpAndSettle();

    await openNewThemeDialog(tester);
    await saveDialog(tester);

    expect(find.text('Bitte einen Namen eingeben.'), findsOneWidget);
  });

  testWidgets('ungültiger Hex-Wert zeigt Fehlermeldung', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.themes.path),
    );
    await tester.pumpAndSettle();

    await openNewThemeDialog(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'X');
    await tester.enterText(
      find.widgetWithText(TextField, 'Hex, z. B. 3F51B5'),
      'ZZZ',
    );
    await saveDialog(tester);

    expect(find.text('Ungültige Farbe.'), findsOneWidget);
  });

  testWidgets('Bearbeiten ändert den Namen in der Liste', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.themes.path),
    );
    await tester.pumpAndSettle();

    await createTheme(tester, name: 'Ozean', hex: '1976D2');

    await tester.tap(find.byTooltip('Bearbeiten'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Wald');
    await saveDialog(tester);

    expect(find.text('Wald'), findsOneWidget);
    expect(find.text('Ozean'), findsNothing);
  });

  testWidgets('Löschen entfernt das Design', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.themes.path),
    );
    await tester.pumpAndSettle();

    await createTheme(tester, name: 'Ozean', hex: '1976D2');

    await tester.tap(find.byTooltip('Löschen'));
    await tester.pumpAndSettle();

    expect(find.text('Ozean'), findsNothing);
  });

  testWidgets('Standard hat keine Bearbeiten/Löschen-Knöpfe', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.themes.path),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Bearbeiten'), findsNothing);
    expect(find.byTooltip('Löschen'), findsNothing);
  });
}
