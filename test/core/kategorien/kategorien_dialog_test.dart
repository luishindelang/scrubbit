import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/app/router/routes.dart';
import 'package:scrubbit/core/household/household_repository.dart';
import 'package:scrubbit/core/kategorien/kategorien_repository.dart';
import 'package:scrubbit/core/network/network.dart';

import '../../test_app.dart';
import '../household/fake_household_repository.dart';
import 'fake_kategorien_repository.dart';

void main() {
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openDialog(
    WidgetTester tester,
    FakeKategorienRepository repository,
  ) async {
    tester.view.physicalSize = const Size(1440, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      await buildTestApp(
        initialLocation: AppRoute.uebersicht.path,
        overrides: [
          householdRepositoryProvider.overrideWithValue(
            FakeHouseholdRepository([anna]),
          ),
          kategorienRepositoryProvider.overrideWithValue(repository),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, find.widgetWithText(ActionChip, 'Kategorien'));
  }

  final neuFeld = find.widgetWithText(TextField, 'Neue Kategorie …');

  Future<void> anlegen(WidgetTester tester, String name) async {
    await tester.enterText(neuFeld, name);
    await tap(tester, find.byTooltip('Kategorie anlegen'));
  }

  Future<void> umbenennen(WidgetTester tester, String name) async {
    await tester.enterText(find.widgetWithText(TextField, 'Bad'), name);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  testWidgets('neue Kategorie ohne Emoji-Wahl bekommt 📁', (tester) async {
    final repository = FakeKategorienRepository();
    await openDialog(tester, repository);

    await anlegen(tester, 'Garten');

    expect(repository.angelegt, [('a', '📁', 'Garten')]);
    expect(find.widgetWithText(TextField, 'Garten'), findsOneWidget);
  });

  testWidgets('Tippen neben den Dialog schließt ihn', (tester) async {
    await openDialog(tester, FakeKategorienRepository());

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(find.text('Deine Kategorien'), findsNothing);
  });

  testWidgets('offener Name wird beim Schließen gespeichert', (tester) async {
    final repository = FakeKategorienRepository(kategorien: [bad]);
    await openDialog(tester, repository);

    await tester.enterText(find.widgetWithText(TextField, 'Bad'), 'WC');
    await tap(tester, find.byTooltip('Fertig'));

    expect(repository.geaendert.single.name, 'WC');
  });

  testWidgets('leerer Name legt nichts an', (tester) async {
    final repository = FakeKategorienRepository();
    await openDialog(tester, repository);

    await anlegen(tester, '   ');

    expect(repository.angelegt, isEmpty);
  });

  testWidgets('neuer Name und Enter speichert', (tester) async {
    final repository = FakeKategorienRepository(kategorien: [bad]);
    await openDialog(tester, repository);

    await umbenennen(tester, 'Gäste-WC');

    final k = repository.geaendert.single;
    expect((k.id, k.name, k.emoji), ('k2', 'Gäste-WC', '🛁'));
  });

  testWidgets('leerer Name beim Ändern behält den alten', (tester) async {
    final repository = FakeKategorienRepository(kategorien: [bad]);
    await openDialog(tester, repository);

    await umbenennen(tester, '');

    expect(repository.geaendert, isEmpty);
    expect(find.widgetWithText(TextField, 'Bad'), findsOneWidget);
  });

  testWidgets('Löschen fragt erst nach, Abbrechen löscht nicht', (
    tester,
  ) async {
    final repository = FakeKategorienRepository(kategorien: [bad]);
    await openDialog(tester, repository);

    await tap(tester, find.byTooltip('Kategorie löschen'));
    expect(find.text('„Bad“ löschen?'), findsOneWidget);
    expect(
      find.text('Aktuelle und künftige Aufgaben verlieren die Kategorie.'),
      findsOneWidget,
    );
    await tap(tester, find.text('Abbrechen'));

    expect(repository.geloescht, isEmpty);
    expect(find.widgetWithText(TextField, 'Bad'), findsOneWidget);
  });

  for (final auchErledigte in [false, true]) {
    testWidgets('Löschen mit Schalter ${auchErledigte ? 'an' : 'aus'} '
        'kommt im Repo an', (tester) async {
      final repository = FakeKategorienRepository(kategorien: [bad]);
      await openDialog(tester, repository);

      await tap(tester, find.byTooltip('Kategorie löschen'));
      if (auchErledigte) {
        await tap(
          tester,
          find.widgetWithText(
            SwitchListTile,
            'Auch bei erledigten Aufgaben entfernen',
          ),
        );
      }
      await tap(tester, find.text('Löschen'));

      expect(repository.geloescht, [('k2', auchErledigte)]);
      expect(find.widgetWithText(TextField, 'Bad'), findsNothing);
    });
  }

  testWidgets('Fehler beim Anlegen erscheint als SnackBar', (tester) async {
    await openDialog(
      tester,
      FakeKategorienRepository(writeError: const NetworkException('Kaputt')),
    );

    await anlegen(tester, 'Garten');

    expect(
      find.widgetWithText(
        SnackBar,
        'Keine Verbindung zum Server. Bitte Internet prüfen und erneut versuchen.',
      ),
      findsWidgets,
    );
  });
}
