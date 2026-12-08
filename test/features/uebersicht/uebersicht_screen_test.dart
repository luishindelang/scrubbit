import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/app/app.dart';
import 'package:scrubbit/app/router/routes.dart';
import 'package:scrubbit/core/household/household_repository.dart';
import 'package:scrubbit/core/kategorien/kategorien_repository.dart';
import 'package:scrubbit/core/modus/modus_provider.dart';

import '../../core/household/fake_household_repository.dart';
import '../../core/kategorien/fake_kategorien_repository.dart';
import '../../test_app.dart';

void main() {
  for (final (tooltip, title) in [
    ('Gutscheine', 'Gutscheine'),
    ('Nutzer-Einstellungen', 'Nutzer-Einstellungen'),
    ('Zuverlässigkeit', 'Zuverlässigkeit'),
  ]) {
    testWidgets('Übersicht führt zu $title', (tester) async {
      await tester.pumpWidget(
        await buildTestApp(initialLocation: AppRoute.uebersicht.path),
      );
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Übersicht & Punkte'), findsOneWidget);

      await tester.tap(find.byTooltip(tooltip));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, title), findsOneWidget);
    });
  }

  Future<void> pumpMitKategorien(WidgetTester tester) async {
    await tester.pumpWidget(
      await buildTestApp(
        initialLocation: AppRoute.uebersicht.path,
        overrides: [
          householdRepositoryProvider.overrideWithValue(
            FakeHouseholdRepository([anna]),
          ),
          kategorienRepositoryProvider.overrideWithValue(
            FakeKategorienRepository(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Knopf Kategorien öffnet im Eltern-Modus den Dialog', (
    tester,
  ) async {
    await pumpMitKategorien(tester);

    await tester.tap(find.byTooltip('Kategorien'));
    await tester.pumpAndSettle();

    expect(find.text('Deine Kategorien'), findsOneWidget);
  });

  testWidgets('im Kinder-Modus fehlt der Knopf Kategorien', (tester) async {
    await pumpMitKategorien(tester);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(App)),
    );
    await container.read(modusProvider.notifier).sperren();
    await tester.pumpAndSettle();

    expect(find.byTooltip('Kategorien'), findsNothing);
  });
}
