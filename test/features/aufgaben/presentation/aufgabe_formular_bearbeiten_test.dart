import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/core/household/household_repository.dart';
import 'package:scrubbit/core/kategorien/kategorien_repository.dart';
import 'package:scrubbit/core/modus/modus_provider.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';
import 'package:scrubbit/core/widgets/bild_knopf.dart';
import 'package:scrubbit/features/aufgaben/presentation/aufgabe_formular.dart';

import '../../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../../core/household/fake_household_repository.dart';
import '../../../core/kategorien/fake_kategorien_repository.dart';
import '../../../core/nutzer/fake_members_repository.dart';
import '../../../test_app.dart';

void main() {
  final heute = DateTime(2026, 12, 7);
  final gestern = DateTime(2026, 12, 6);

  final einmalig = Aufgabe(
    id: 'x1',
    householdId: 'a',
    emoji: '🧹',
    titel: 'Putzen',
    art: Art.einmalig,
    wichtig: true,
    kategorieId: 'k1',
    punkte: 3,
    nutzer: const ['u2', 'u3'],
    werModus: WerModus.alle,
    notiz: 'unter dem Tisch',
    wann: Wann.heute,
    // Gestern: Bleibt das Wann unberührt, darf es nicht auf heute rutschen.
    tage: [DateTimeRange(start: gestern, end: gestern)],
    uhrzeitVon: const TimeOfDay(hour: 17, minute: 0),
    uhrzeitBis: const TimeOfDay(hour: 18, minute: 0),
  );

  final wiederkehrend = Aufgabe(
    id: 'x2',
    householdId: 'a',
    emoji: '🧹',
    titel: 'Putzen',
    art: Art.wiederkehrend,
    rhythmusAnzahl: 2,
    rhythmusEinheit: RhythmusEinheit.wochen,
    wochentage: const [1, 4],
    verknuepfung: Verknuepfung.und,
    beginnt: DateTime(2026, 12, 10),
    endet: Endet.anzahl,
    endetAnzahl: 5,
  );

  Future<BuildContext> start(
    WidgetTester tester,
    FakeAufgabenRepository repository,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      await buildTestApp(
        overrides: [
          uhrProvider.overrideWithValue(() => heute),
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
    return tester.element(find.byType(Scaffold).first);
  }

  Future<void> oeffne(
    WidgetTester tester,
    Aufgabe aufgabe, {
    FakeAufgabenRepository? repository,
  }) async {
    final context = await start(tester, repository ?? FakeAufgabenRepository());
    showAufgabeBearbeiten(context, aufgabe);
    await tester.pumpAndSettle();
  }

  Future<void> tippe(WidgetTester tester, Finder ziel) async {
    await tester.ensureVisible(ziel);
    await tester.pumpAndSettle();
    await tester.tap(ziel);
    await tester.pumpAndSettle();
  }

  Finder key(String name) => find.byKey(ValueKey(name));
  Finder wahl(String label) => find.widgetWithText(ChoiceChip, label);
  Finder filter(String label) => find.widgetWithText(FilterChip, label);
  final speichern = find.byWidgetPredicate(
    (w) => w is BildKnopf && w.label == 'Speichern',
  );
  final dialog = find.byType(AlertDialog);
  final dialogLoeschen = find.descendant(
    of: dialog,
    matching: find.text('Löschen'),
  );
  final dialogAbbrechen = find.descendant(
    of: dialog,
    matching: find.text('Abbrechen'),
  );

  String feld(WidgetTester tester, String name) =>
      tester.widget<TextField>(key(name)).controller!.text;

  testWidgets('Formular mit Aufgabe ist vorbelegt', (tester) async {
    await oeffne(tester, einmalig);

    expect(feld(tester, 'aufgabe-emoji'), '🧹');
    expect(feld(tester, 'aufgabe-name'), 'Putzen');
    expect(
      tester
          .widget<IconButton>(
            find.ancestor(
              of: find.byTooltip('Wichtig'),
              matching: find.byType(IconButton),
            ),
          )
          .isSelected,
      isTrue,
    );
    expect(tester.widget<Text>(key('punkte-wert')).data, '3');
    expect(find.text('🍳 Küche'), findsOneWidget);
    expect(tester.widget<FilterChip>(filter('Bea')).selected, isTrue);
    expect(tester.widget<FilterChip>(filter('Cem')).selected, isTrue);
    expect(tester.widget<FilterChip>(filter('alex')).selected, isFalse);
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );
    expect(find.textContaining('17:00'), findsOneWidget);

    await tippe(tester, key('pille-notiz'));
    expect(feld(tester, 'aufgabe-notiz'), 'unter dem Tisch');
  });

  testWidgets(
    'Speichern ändert mit gleicher id und neuem Titel, Formular schließt',
    (tester) async {
      final repository = FakeAufgabenRepository();
      await oeffne(tester, einmalig, repository: repository);

      await tester.enterText(key('aufgabe-name'), 'Wischen');
      await tester.pumpAndSettle();
      await tippe(tester, speichern);

      final a = repository.geaendert.single;
      expect((a.id, a.titel, a.emoji, a.punkte), ('x1', 'Wischen', '🧹', 3));
      expect(repository.angelegt, isEmpty);
      expect(find.byType(AufgabeFormular), findsNothing);
    },
  );

  testWidgets('Wann unberührt lässt wann und tage wie gespeichert', (
    tester,
  ) async {
    final repository = FakeAufgabenRepository();
    await oeffne(tester, einmalig, repository: repository);

    await tippe(tester, speichern);

    final a = repository.geaendert.single;
    expect(a.wann, Wann.heute);
    expect(a.tage, einmalig.tage);
    expect(a.verknuepfung, isNull);
  });

  testWidgets('Wann geändert setzt neue Tage', (tester) async {
    final repository = FakeAufgabenRepository();
    await oeffne(tester, einmalig, repository: repository);

    await tippe(tester, key('pille-wann'));
    await tippe(tester, wahl('Morgen'));
    await tippe(tester, speichern);

    final morgen = DateTime(2026, 12, 8);
    final a = repository.geaendert.single;
    expect(a.wann, Wann.morgen);
    expect(a.tage, [DateTimeRange(start: morgen, end: morgen)]);
  });

  testWidgets('wiederkehrende Aufgabe zeigt Rhythmus, Beginn und Ende', (
    tester,
  ) async {
    final repository = FakeAufgabenRepository();
    await oeffne(tester, wiederkehrend, repository: repository);

    expect(
      find.descendant(
        of: key('pille-wiederholen'),
        matching: find.textContaining('alle 2 Wochen'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: key('pille-wann'),
        matching: find.textContaining('5-mal'),
      ),
      findsOneWidget,
    );

    await tippe(tester, speichern);

    final a = repository.geaendert.single;
    expect(a.id, 'x2');
    expect(a.art, Art.wiederkehrend);
    expect(
      (a.rhythmusAnzahl, a.rhythmusEinheit, a.verknuepfung),
      (2, RhythmusEinheit.wochen, Verknuepfung.und),
    );
    expect(a.wochentage, [1, 4]);
    expect(
      (a.beginnt, a.endet, a.endetAnzahl),
      (DateTime(2026, 12, 10), Endet.anzahl, 5),
    );
  });

  testWidgets('Löschen-Knopf gibt es nur im Bearbeiten-Modus', (tester) async {
    final context = await start(tester, FakeAufgabenRepository());
    showAufgabeFormular(context);
    await tester.pumpAndSettle();
    expect(find.byType(AufgabeFormular), findsOneWidget);
    expect(find.text('Löschen'), findsNothing);

    await tester.tap(find.byTooltip('Schließen'));
    await tester.pumpAndSettle();
    showAufgabeBearbeiten(context, einmalig);
    await tester.pumpAndSettle();

    expect(find.text('Löschen'), findsOneWidget);
  });

  testWidgets('Löschen öffnet den Dialog mit Titel und Text', (tester) async {
    await oeffne(tester, einmalig);

    await tippe(tester, find.text('Löschen'));

    expect(dialog, findsOneWidget);
    expect(find.text('„Putzen“ löschen?'), findsOneWidget);
    expect(
      find.text(
        'Die Aufgabe verschwindet für alle. '
        'Gesammelte Punkte und der Verlauf bleiben.',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'Abbrechen im Dialog ändert nichts und lässt das Formular offen',
    (tester) async {
      final repository = FakeAufgabenRepository();
      await oeffne(tester, einmalig, repository: repository);
      await tippe(tester, find.text('Löschen'));

      await tippe(tester, dialogAbbrechen);

      expect(dialog, findsNothing);
      expect(find.byType(AufgabeFormular), findsOneWidget);
      expect(repository.geloescht, isEmpty);
    },
  );

  testWidgets(
    'Löschen bestätigen ruft loeschen mit der id und schließt alles',
    (tester) async {
      final repository = FakeAufgabenRepository();
      await oeffne(tester, einmalig, repository: repository);
      await tippe(tester, find.text('Löschen'));

      await tippe(tester, dialogLoeschen);

      expect(repository.geloescht, ['x1']);
      expect(dialog, findsNothing);
      expect(find.byType(AufgabeFormular), findsNothing);
    },
  );

  testWidgets('Fehler beim Löschen zeigt den Text, Formular bleibt offen', (
    tester,
  ) async {
    final repository = FakeAufgabenRepository(
      error: const NetworkException('Kaputt'),
    );
    await oeffne(tester, einmalig, repository: repository);
    await tippe(tester, find.text('Löschen'));

    await tippe(tester, dialogLoeschen);

    expect(find.byType(AufgabeFormular), findsOneWidget);
    expect(
      find.text(
        'Keine Verbindung zum Server. Bitte Internet prüfen und erneut versuchen.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Fehler beim Ändern zeigt den Text, Formular bleibt offen', (
    tester,
  ) async {
    await oeffne(
      tester,
      einmalig,
      repository: FakeAufgabenRepository(
        error: const NetworkException('Kaputt'),
      ),
    );

    await tippe(tester, speichern);

    expect(find.byType(AufgabeFormular), findsOneWidget);
    expect(
      find.text(
        'Keine Verbindung zum Server. Bitte Internet prüfen und erneut versuchen.',
      ),
      findsOneWidget,
    );
    expect(feld(tester, 'aufgabe-name'), 'Putzen');
  });

  testWidgets('showAufgabeBearbeiten öffnet im Kinder-Modus nichts', (
    tester,
  ) async {
    final context = await start(tester, FakeAufgabenRepository());
    await ProviderScope.containerOf(
      context,
    ).read(modusProvider.notifier).sperren();
    await tester.pumpAndSettle();

    showAufgabeBearbeiten(context, einmalig);
    await tester.pumpAndSettle();

    expect(find.byType(AufgabeFormular), findsNothing);
  });

  testWidgets('showAufgabeBearbeiten öffnet im Eltern-Modus das Formular', (
    tester,
  ) async {
    await oeffne(tester, einmalig);

    expect(find.byType(AufgabeFormular), findsOneWidget);
  });
}
