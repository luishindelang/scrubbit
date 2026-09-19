import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/app/router/routes.dart';
import 'package:flutter_template/core/theme/theme.dart';
import 'package:flutter_template/features/settings/application/theme_presets_provider.dart';
import 'package:flutter_template/features/settings/presentation/theme_edit_screen.dart';
import 'package:flutter_template/features/settings/presentation/themes_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_app.dart';

void main() {
  ThemePresetsNotifier notifierOf(WidgetTester tester) =>
      ProviderScope.containerOf(
        tester.element(find.byType(ThemesScreen)),
      ).read(themePresetsProvider.notifier);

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

    await notifierOf(tester).add('Ozean', const ThemeSpec(seed: Colors.red));
    await tester.pumpAndSettle();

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

  testWidgets('Neues Design öffnet den Editor', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.themes.path),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Neues Design'));
    await tester.pumpAndSettle();

    expect(find.byType(ThemeEditScreen), findsOneWidget);
  });

  testWidgets('Stift öffnet den Editor mit dem Design', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.themes.path),
    );
    await tester.pumpAndSettle();

    await notifierOf(tester).add('Ozean', ThemeSpec.standard);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Bearbeiten'));
    await tester.pumpAndSettle();

    final nameField = tester.widget<TextField>(
      find.widgetWithText(TextField, 'Name'),
    );
    expect(nameField.controller!.text, 'Ozean');
  });

  testWidgets('Löschen entfernt das Design', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.themes.path),
    );
    await tester.pumpAndSettle();

    await notifierOf(
      tester,
    ).add('Ozean', const ThemeSpec(seed: Color(0xFF1976D2)));
    await tester.pumpAndSettle();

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
