import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/core/household/household_repository.dart';
import 'package:scrubbit/core/kategorien/kategorien_repository.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';
import 'package:scrubbit/core/widgets/bild_knopf.dart';

import '../../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../../core/household/fake_household_repository.dart';
import '../../../core/kategorien/fake_kategorien_repository.dart';
import '../../../core/nutzer/fake_members_repository.dart';
import '../../../test_app.dart';

void main() {
  late FakeAufgabenRepository repository;

  Finder key(String name) => find.byKey(ValueKey(name));
  Finder wahl(String label) => find.widgetWithText(ChoiceChip, label);
  Finder filter(String label) => find.widgetWithText(FilterChip, label);
  Finder inPille(String name, String text) =>
      find.descendant(of: key(name), matching: find.textContaining(text));

  final weiter = find.widgetWithText(FilledButton, 'Weiter');
  final speichern = find.byWidgetPredicate(
    (w) => w is BildKnopf && w.label == 'Speichern',
  );
  bool aktiv(WidgetTester tester) =>
      tester.widget<FilledButton>(weiter).onPressed != null;

  Future<void> tippe(WidgetTester tester, Finder ziel) async {
    await tester.ensureVisible(ziel);
    await tester.pumpAndSettle();
    await tester.tap(ziel);
    await tester.pumpAndSettle();
  }

  Future<void> schreibe(WidgetTester tester, String name, String text) async {
    await tester.enterText(key(name), text);
    await tester.pumpAndSettle();
  }

  /// Formular mit Emoji und Name, Editor auf „Wiederholen“.
  Future<void> oeffne(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    repository = FakeAufgabenRepository();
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
    await schreibe(tester, 'aufgabe-emoji', '🧹');
    await schreibe(tester, 'aufgabe-name', 'Fegen');
    await tippe(tester, key('pille-wiederholen'));
    await tippe(tester, wahl('Wiederholen'));
  }

  testWidgets('Wiederholen lässt sich ohne Wann speichern', (tester) async {
    await oeffne(tester);

    await tippe(tester, weiter);
    await tippe(tester, speichern);

    final a = repository.angelegt.single;
    expect((a.art, a.wann), (Art.wiederkehrend, null));
    expect((a.rhythmusAnzahl, a.rhythmusEinheit), (1, RhythmusEinheit.tage));
  });

  testWidgets('die Zahl ist tippbar und geht mit weniger nicht unter 1', (
    tester,
  ) async {
    await oeffne(tester);
    final weniger = find.byTooltip('weniger');
    String zahl() =>
        tester.widget<TextField>(key('rhythmus-anzahl')).controller!.text;

    await schreibe(tester, 'rhythmus-anzahl', '3');
    await tippe(tester, weniger);
    expect(zahl(), '2');

    await tippe(tester, weniger);
    // Bei 1 darf der Knopf gesperrt oder ganz weg sein.
    if (weniger.evaluate().isNotEmpty) await tippe(tester, weniger);
    expect(zahl(), '1');
    await tippe(tester, weiter);
    await tippe(tester, speichern);
    expect(repository.angelegt.single.rhythmusAnzahl, 1);
  });

  testWidgets('Wochentage kommen erst per Schalter, zwei brauchen UND/ODER', (
    tester,
  ) async {
    await oeffne(tester);
    await tippe(tester, find.text('Wochen'));
    expect(filter('Mo'), findsNothing);

    await tippe(tester, find.text('An bestimmten Wochentagen'));
    await tippe(tester, filter('Mo'));
    await tippe(tester, filter('Do'));
    expect(aktiv(tester), isFalse);

    await tippe(tester, find.text('ODER'));
    await tippe(tester, weiter);
    await tippe(tester, speichern);

    final a = repository.angelegt.single;
    expect(a.wochentage, unorderedEquals([1, 4]));
    expect(a.verknuepfung, Verknuepfung.oder);
  });

  testWidgets('bei Monaten landet der Kalendertag ohne Zeitspanne-Chip', (
    tester,
  ) async {
    await oeffne(tester);
    await tippe(tester, find.text('Monate'));
    expect(filter('Zeitspanne'), findsNothing);

    final tag = DateTime(2026, 12, 15);
    await tippe(tester, find.byKey(ValueKey(tag)));
    await tippe(tester, weiter);
    await tippe(tester, speichern);

    expect(repository.angelegt.single.kalendertage, [tag]);
  });

  testWidgets('Ab dem Abhaken steht in der Pille', (tester) async {
    await oeffne(tester);

    await tippe(tester, find.text('Ab dem Abhaken zählen'));

    expect(inPille('pille-wiederholen', 'ab dem Abhaken'), findsOneWidget);
  });

  testWidgets('Nach Anzahl in der Wann-Pille landet in endetAnzahl', (
    tester,
  ) async {
    await oeffne(tester);
    expect(inPille('pille-wann', 'Ab sofort'), findsOneWidget);

    await tippe(tester, key('pille-wann'));
    await tippe(tester, wahl('Nach Anzahl'));
    await tippe(tester, find.byTooltip('mehr Wiederholungen'));
    await tippe(tester, weiter);
    await tippe(tester, speichern);

    final a = repository.angelegt.single;
    expect((a.endet, a.endetAnzahl), (Endet.anzahl, 11));
  });

  testWidgets('zurück auf Einmalig ist Wann Pflicht und kein Rhythmus da', (
    tester,
  ) async {
    await oeffne(tester);

    await tippe(tester, wahl('Einmalig'));
    expect(aktiv(tester), isFalse);

    await tippe(tester, key('pille-wann'));
    await tippe(tester, wahl('Heute'));
    await tippe(tester, weiter);
    await tippe(tester, speichern);

    final a = repository.angelegt.single;
    expect(
      (a.art, a.rhythmusAnzahl, a.rhythmusEinheit),
      (Art.einmalig, null, null),
    );
  });
}
