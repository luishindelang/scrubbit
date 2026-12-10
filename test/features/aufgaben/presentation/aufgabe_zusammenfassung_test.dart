import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/core/household/household_repository.dart';
import 'package:scrubbit/core/kategorien/kategorien_repository.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';
import 'package:scrubbit/core/widgets/aufgaben_karte.dart';
import 'package:scrubbit/core/widgets/bild_knopf.dart';
import 'package:scrubbit/features/aufgaben/presentation/aufgabe_formular.dart';
import 'package:scrubbit/features/aufgaben/presentation/aufgabe_zusammenfassung.dart';

import '../../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../../core/household/fake_household_repository.dart';
import '../../../core/kategorien/fake_kategorien_repository.dart';
import '../../../core/nutzer/fake_members_repository.dart';
import '../../../test_app.dart';

void main() {
  Future<void> oeffne(
    WidgetTester tester,
    FakeAufgabenRepository repository,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      await buildTestApp(
        overrides: [
          uhrProvider.overrideWithValue(() => DateTime(2026, 12, 7)),
          householdRepositoryProvider.overrideWithValue(
            FakeHouseholdRepository([anna]),
          ),
          membersRepositoryProvider.overrideWithValue(FakeMembersRepository()),
          kategorienRepositoryProvider.overrideWithValue(
            FakeKategorienRepository(),
          ),
          aufgabenRepositoryProvider.overrideWithValue(repository),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Neue Aufgabe'));
    await tester.pumpAndSettle();
  }

  Future<void> tippe(WidgetTester tester, Finder ziel) async {
    await tester.ensureVisible(ziel);
    await tester.pumpAndSettle();
    await tester.tap(ziel);
    await tester.pumpAndSettle();
  }

  Future<void> schreibe(WidgetTester tester, String key, String text) async {
    await tester.enterText(find.byKey(ValueKey(key)), text);
    await tester.pumpAndSettle();
  }

  Finder key(String name) => find.byKey(ValueKey(name));
  Finder filter(String label) => find.widgetWithText(FilterChip, label);
  final weiter = find.widgetWithText(FilledButton, 'Weiter');
  final zurueck = find.widgetWithText(TextButton, 'Zurück');
  final speichern = find.byWidgetPredicate(
    (w) => w is BildKnopf && w.label == 'Speichern',
  );
  final vorschau = find.byType(AufgabeZusammenfassung);

  Future<void> ausfuellen(WidgetTester tester) async {
    await schreibe(tester, 'aufgabe-emoji', '🧹');
    await schreibe(tester, 'aufgabe-name', 'Fegen');
    await tippe(tester, key('pille-wann'));
    await tippe(tester, find.widgetWithText(ChoiceChip, 'Heute'));
  }

  testWidgets('Weiter ist gesperrt bis vollständig, zeigt die Vorschau ohne zu '
      'speichern', (tester) async {
    final repository = FakeAufgabenRepository();
    await oeffne(tester, repository);
    expect(tester.widget<FilledButton>(weiter).onPressed, isNull);

    await ausfuellen(tester);
    await tippe(tester, weiter);

    expect(vorschau, findsOneWidget);
    expect(repository.angelegt, isEmpty);
  });

  testWidgets('Vorschau zeigt Titel, Wann, Kategorie, Notiz, Punkte und Wer', (
    tester,
  ) async {
    await oeffne(tester, FakeAufgabenRepository());
    await ausfuellen(tester);
    await tippe(tester, key('pille-kategorie'));
    await tippe(tester, find.widgetWithText(ChoiceChip, '🍳 Küche'));
    await tippe(tester, key('pille-notiz'));
    await schreibe(tester, 'aufgabe-notiz', 'unter dem Tisch');
    await tippe(tester, find.byTooltip('mehr Punkte'));
    await tippe(tester, filter('Bea'));
    await tippe(tester, weiter);

    expect(find.byType(AufgabenKarte), findsOneWidget);
    for (final text in ['Fegen', 'Heute', '🍳 Küche', 'unter dem Tisch']) {
      expect(find.text(text), findsWidgets, reason: text);
    }
    expect(find.textContaining('2 Punkte'), findsWidgets);
    expect(find.textContaining('Bea'), findsWidgets);
  });

  testWidgets('ODER und UND stehen nur bei Alle oder zwei Personen', (
    tester,
  ) async {
    await oeffne(tester, FakeAufgabenRepository());
    await ausfuellen(tester);
    await tippe(tester, filter('Bea'));
    await tippe(tester, weiter);
    expect(find.text('ODER – einer reicht'), findsNothing);
    expect(find.text('UND – alle Gewählten'), findsNothing);

    await tippe(tester, zurueck);
    await tippe(tester, filter('Cem'));
    await tippe(tester, weiter);
    expect(find.text('ODER – einer reicht'), findsOneWidget);

    await tippe(tester, zurueck);
    await tippe(tester, find.text('Jede gewählte Person muss mitmachen'));
    await tippe(tester, weiter);
    expect(find.text('UND – alle Gewählten'), findsOneWidget);
  });

  testWidgets('Zurück zeigt das Formular mit den alten Eingaben', (
    tester,
  ) async {
    await oeffne(tester, FakeAufgabenRepository());
    await ausfuellen(tester);
    await tippe(tester, weiter);

    await tippe(tester, zurueck);

    expect(vorschau, findsNothing);
    expect(find.widgetWithText(TextField, 'Fegen'), findsOneWidget);
    expect(tester.widget<FilledButton>(weiter).onPressed, isNotNull);
  });

  testWidgets('System-Zurück in der Vorschau führt ins Formular', (
    tester,
  ) async {
    await oeffne(tester, FakeAufgabenRepository());
    await ausfuellen(tester);
    await tippe(tester, weiter);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(vorschau, findsNothing);
    expect(find.byType(AufgabeFormular), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Fegen'), findsOneWidget);
  });

  testWidgets('der Haken speichert und schließt das Formular', (tester) async {
    final repository = FakeAufgabenRepository();
    await oeffne(tester, repository);
    await ausfuellen(tester);
    await tippe(tester, weiter);

    await tippe(tester, speichern);

    expect(repository.angelegt.single.titel, 'Fegen');
    expect(find.byType(AufgabeFormular), findsNothing);
  });

  testWidgets('Speicherfehler bleibt als Text in der Vorschau', (tester) async {
    await oeffne(
      tester,
      FakeAufgabenRepository(error: const NetworkException('Kaputt')),
    );
    await ausfuellen(tester);
    await tippe(tester, weiter);

    await tippe(tester, speichern);

    expect(vorschau, findsOneWidget);
    expect(
      find.text(
        'Keine Verbindung zum Server. Bitte Internet prüfen und erneut versuchen.',
      ),
      findsOneWidget,
    );
  });
}
