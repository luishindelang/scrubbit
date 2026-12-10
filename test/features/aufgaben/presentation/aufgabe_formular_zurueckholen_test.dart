import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/core/household/household_repository.dart';
import 'package:scrubbit/core/kategorien/kategorien_repository.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';
import 'package:scrubbit/core/widgets/app_flaeche.dart';
import 'package:scrubbit/core/widgets/bild_knopf.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/features/aufgaben/presentation/aufgabe_formular.dart';

import '../../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../../core/household/fake_household_repository.dart';
import '../../../core/kategorien/fake_kategorien_repository.dart';
import '../../../core/nutzer/fake_members_repository.dart';
import '../../../test_app.dart';

void main() {
  final heute = DateTime(2026, 12, 7);

  Aufgabe vorlage({
    String? kategorieId = 'k1',
    List<String> nutzer = const ['u2', 'u3'],
    Art art = Art.einmalig,
  }) => Aufgabe(
    id: 'alt',
    householdId: 'a',
    emoji: '🧹',
    titel: 'Putzen',
    art: art,
    wichtig: true,
    kategorieId: kategorieId,
    punkte: 3,
    nutzer: nutzer,
    werModus: WerModus.alle,
    notiz: 'unter dem Tisch',
    geloescht: true,
    rhythmusAnzahl: art == Art.wiederkehrend ? 2 : null,
    rhythmusEinheit: art == Art.wiederkehrend ? RhythmusEinheit.wochen : null,
  );

  Future<void> oeffne(
    WidgetTester tester,
    Aufgabe v, {
    FakeAufgabenRepository? repository,
  }) async {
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
          aufgabenRepositoryProvider.overrideWithValue(
            repository ?? FakeAufgabenRepository(vorlagenListe: [v]),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(Scaffold).first);
    zeigeFlaeche<void>(context, AufgabeFormular(vorlage: v));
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
  final weiter = find.widgetWithText(FilledButton, 'Weiter');
  final speichern = find.byWidgetPredicate(
    (w) => w is BildKnopf && w.label == 'Speichern',
  );
  String feld(WidgetTester tester, String name) =>
      tester.widget<TextField>(key(name)).controller!.text;

  testWidgets(
    'Vorlage belegt Emoji, Name, Punkte, Wer, Kategorie, wichtig vor',
    (tester) async {
      await oeffne(tester, vorlage());

      expect(feld(tester, 'aufgabe-emoji'), '🧹');
      expect(feld(tester, 'aufgabe-name'), 'Putzen');
      expect(tester.widget<Text>(key('punkte-wert')).data, '3');
      expect(find.text('🍳 Küche'), findsOneWidget);
      expect(tester.widget<FilterChip>(filter('Bea')).selected, isTrue);
      expect(tester.widget<FilterChip>(filter('Cem')).selected, isTrue);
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
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isTrue,
      );
    },
  );

  testWidgets('Vorlage belegt die Notiz vor', (tester) async {
    await oeffne(tester, vorlage());

    await tippe(tester, key('pille-notiz'));

    expect(feld(tester, 'aufgabe-notiz'), 'unter dem Tisch');
  });

  testWidgets('Formular mit Vorlage zeigt keine Vorlagenliste', (tester) async {
    await oeffne(tester, vorlage());

    expect(key('vorlagen-liste'), findsNothing);
  });

  testWidgets('Weiter bleibt gesperrt, bis ein Wann gewählt ist', (
    tester,
  ) async {
    await oeffne(tester, vorlage());
    expect(tester.widget<FilledButton>(weiter).onPressed, isNull);

    await tippe(tester, key('pille-wann'));
    await tippe(tester, wahl('Heute'));

    expect(tester.widget<FilledButton>(weiter).onPressed, isNotNull);
  });

  testWidgets('Speichern legt neu an: id null, alte Werte, neuer Termin', (
    tester,
  ) async {
    final repository = FakeAufgabenRepository();
    await oeffne(tester, vorlage(), repository: repository);

    await tippe(tester, key('pille-wann'));
    await tippe(tester, wahl('Morgen'));
    await tippe(tester, weiter);
    await tippe(tester, speichern);

    final a = repository.angelegt.single;
    final morgen = DateTime(2026, 12, 8);
    expect((a.id, a.emoji, a.titel, a.punkte), (null, '🧹', 'Putzen', 3));
    expect(
      (a.wichtig, a.kategorieId, a.notiz),
      (true, 'k1', 'unter dem Tisch'),
    );
    expect(a.nutzer, ['u2', 'u3']);
    expect(a.werModus, WerModus.alle);
    expect(a.wann, Wann.morgen);
    expect(a.tage, [DateTimeRange(start: morgen, end: morgen)]);
    expect(a.geloescht, isFalse);
    expect(repository.geaendert, isEmpty);
    expect(repository.geloescht, isEmpty);
    expect(find.byType(AufgabeFormular), findsNothing);
  });

  testWidgets('fehlende Kategorie und Nutzer lassen die Felder leer', (
    tester,
  ) async {
    await oeffne(tester, vorlage(kategorieId: 'weg', nutzer: const ['weg']));

    expect(tester.takeException(), isNull);
    expect(find.text('🍳 Küche'), findsNothing);
    for (final n in ['alex', 'Bea', 'Cem']) {
      expect(tester.widget<FilterChip>(filter(n)).selected, isFalse);
    }
    expect(feld(tester, 'aufgabe-name'), 'Putzen');
  });

  testWidgets('wiederkehrende Vorlage startet auf Wiederholen', (tester) async {
    await oeffne(tester, vorlage(art: Art.wiederkehrend));
    await tippe(tester, key('pille-wiederholen'));

    expect(tester.widget<ChoiceChip>(wahl('Wiederholen')).selected, isTrue);
  });

  group('showAufgabeZurueckholen', () {
    Future<BuildContext> starte(
      WidgetTester tester,
      FakeAufgabenRepository repository,
    ) async {
      await oeffne(tester, vorlage(), repository: repository);
      await tester.tap(find.byTooltip('Schließen'));
      await tester.pumpAndSettle();
      return tester.element(find.byType(Scaffold).first);
    }

    testWidgets('öffnet das Formular mit den Daten aus dem Repository', (
      tester,
    ) async {
      final context = await starte(
        tester,
        FakeAufgabenRepository(aufgaben: [vorlage()]),
      );

      showAufgabeZurueckholen(context, 'alt');
      await tester.pumpAndSettle();

      expect(find.byType(AufgabeFormular), findsOneWidget);
      expect(feld(tester, 'aufgabe-name'), 'Putzen');
    });

    testWidgets('unbekannte id öffnet nichts', (tester) async {
      final context = await starte(tester, FakeAufgabenRepository());

      showAufgabeZurueckholen(context, 'nix');
      await tester.pumpAndSettle();

      expect(find.byType(AufgabeFormular), findsNothing);
    });

    testWidgets('Fehler beim Laden zeigt die Meldung als SnackBar', (
      tester,
    ) async {
      final context = await starte(
        tester,
        FakeAufgabenRepository(
          error: const NetworkException('Keine Verbindung'),
        ),
      );

      showAufgabeZurueckholen(context, 'alt');
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Keine Verbindung zum Server. Bitte Internet prüfen und erneut versuchen.',
        ),
        findsOneWidget,
      );
      expect(find.byType(AufgabeFormular), findsNothing);
    });
  });
}
