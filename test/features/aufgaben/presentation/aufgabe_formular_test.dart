import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/core/household/household_repository.dart';
import 'package:scrubbit/core/kategorien/kategorien_repository.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/core/neuigkeiten/neuigkeiten_repository.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';
import 'package:scrubbit/core/widgets/bild_knopf.dart';
import 'package:scrubbit/features/aufgaben/presentation/aufgabe_formular.dart';
import 'package:scrubbit/features/aufgaben/presentation/aufgabe_zusammenfassung.dart';

import '../../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../../core/household/fake_household_repository.dart';
import '../../../core/kategorien/fake_kategorien_repository.dart';
import '../../../core/neuigkeiten/fake_neuigkeiten_repository.dart';
import '../../../core/nutzer/fake_members_repository.dart';
import '../../../test_app.dart';

void main() {
  Future<void> oeffne(
    WidgetTester tester,
    FakeAufgabenRepository repository, {
    DateTime? heute,
    FakeKategorienRepository? kategorien,
    FakeNeuigkeitenRepository? neuigkeiten,
  }) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      await buildTestApp(
        overrides: [
          uhrProvider.overrideWithValue(() => heute ?? DateTime(2026, 12, 7)),
          householdRepositoryProvider.overrideWithValue(
            FakeHouseholdRepository([anna]),
          ),
          membersRepositoryProvider.overrideWithValue(FakeMembersRepository()),
          kategorienRepositoryProvider.overrideWithValue(
            kategorien ?? FakeKategorienRepository(),
          ),
          aufgabenRepositoryProvider.overrideWithValue(repository),
          neuigkeitenRepositoryProvider.overrideWithValue(
            neuigkeiten ?? FakeNeuigkeitenRepository(),
          ),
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
  Finder wahl(String label) => find.widgetWithText(ChoiceChip, label);
  Finder filter(String label) => find.widgetWithText(FilterChip, label);

  final weiter = find.widgetWithText(FilledButton, 'Weiter');
  final speichern = find.byWidgetPredicate(
    (w) => w is BildKnopf && w.label == 'Speichern',
  );
  bool aktiv(WidgetTester tester) =>
      tester.widget<FilledButton>(weiter).onPressed != null;

  Future<void> kopf(WidgetTester tester) async {
    await schreibe(tester, 'aufgabe-emoji', '🧹');
    await schreibe(tester, 'aufgabe-name', 'Fegen');
  }

  Future<void> heuteAusfuellen(WidgetTester tester) async {
    await kopf(tester);
    await tippe(tester, key('pille-wann'));
    await tippe(tester, wahl('Heute'));
  }

  testWidgets('Haken ist gesperrt, bis Emoji, Name und Wann da sind', (
    tester,
  ) async {
    await oeffne(tester, FakeAufgabenRepository());
    expect(aktiv(tester), isFalse);

    await schreibe(tester, 'aufgabe-emoji', '🧹');
    await schreibe(tester, 'aufgabe-name', '   ');
    await tippe(tester, key('pille-wann'));
    await tippe(tester, wahl('Heute'));
    expect(aktiv(tester), isFalse, reason: 'Name ist nur Leerraum');

    await schreibe(tester, 'aufgabe-name', 'Fegen');
    expect(aktiv(tester), isTrue);

    await schreibe(tester, 'aufgabe-emoji', '');
    expect(aktiv(tester), isFalse, reason: 'Emoji fehlt');
  });

  testWidgets('Haken ist ohne Wann gesperrt', (tester) async {
    await oeffne(tester, FakeAufgabenRepository());

    await kopf(tester);

    expect(aktiv(tester), isFalse);
  });

  testWidgets('zwei Wochentage sperren, bis UND oder ODER gewählt ist', (
    tester,
  ) async {
    final repository = FakeAufgabenRepository();
    await oeffne(tester, repository);
    await kopf(tester);
    await tippe(tester, key('pille-wann'));
    await tippe(tester, wahl('Diese Woche'));
    await tippe(tester, filter('Mo'));
    await tippe(tester, filter('Mi'));
    expect(aktiv(tester), isFalse);

    await tippe(tester, find.text('ODER'));
    await tippe(tester, weiter);
    await tippe(tester, speichern);

    final a = repository.angelegt.single;
    expect(a.verknuepfung?.name, 'oder');
    expect(a.tage, hasLength(2));
  });

  testWidgets('vergangene Wochentage sind gesperrt, heute nicht', (
    tester,
  ) async {
    await oeffne(
      tester,
      FakeAufgabenRepository(),
      heute: DateTime(2026, 12, 9), // Mittwoch
    );
    await tippe(tester, key('pille-wann'));
    await tippe(tester, wahl('Diese Woche'));

    bool waehlbar(String tag) =>
        tester.widget<FilterChip>(filter(tag)).onSelected != null;
    expect(['Mo', 'Di', 'Mi', 'So'].map(waehlbar), [false, false, true, true]);
  });

  testWidgets('im Datum-Kalender ist Vergangenes gesperrt', (tester) async {
    await oeffne(tester, FakeAufgabenRepository());
    await tippe(tester, key('pille-wann'));
    await tippe(tester, wahl('Datum'));

    await tippe(tester, find.byKey(ValueKey(DateTime(2026, 12, 6))));
    await tippe(tester, find.text('ODER'));

    expect(
      tester
          .widget<BildKnopf>(
            find.byWidgetPredicate(
              (w) => w is BildKnopf && w.label == 'Übernehmen',
            ),
          )
          .onTap,
      isNull,
    );
  });

  testWidgets('Diesen Monat blättert nicht in andere Monate', (tester) async {
    await oeffne(tester, FakeAufgabenRepository());
    await tippe(tester, key('pille-wann'));
    await tippe(tester, wahl('Diesen Monat'));

    expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
  });

  testWidgets('das Zeichen sitzt mittig im Personen-Kreis', (tester) async {
    await oeffne(tester, FakeAufgabenRepository());
    final kreis = find.descendant(
      of: filter('Cem'),
      matching: find.byType(CircleAvatar),
    );
    await tester.ensureVisible(kreis);
    await tester.pumpAndSettle();

    final aussen = tester.getRect(kreis);
    final zeichen = tester.getRect(
      find.descendant(of: kreis, matching: find.text('C')),
    );
    expect((zeichen.center - aussen.center).distance, lessThan(1));
    expect(zeichen.height, lessThan(aussen.height));
    expect(zeichen.width, lessThan(aussen.width));
  });

  testWidgets('speichert Standardwerte und schließt das Formular', (
    tester,
  ) async {
    final repository = FakeAufgabenRepository();
    await oeffne(tester, repository);
    await heuteAusfuellen(tester);

    await tippe(tester, weiter);
    await tippe(tester, speichern);

    final a = repository.angelegt.single;
    final heute = DateTime(2026, 12, 7);
    expect(
      (a.householdId, a.emoji, a.titel, a.art, a.wann),
      ('a', '🧹', 'Fegen', Art.einmalig, Wann.heute),
    );
    expect((a.punkte, a.werModus, a.wichtig), (1, WerModus.einer, false));
    expect(a.nutzer, isEmpty);
    expect(a.tage, [DateTimeRange(start: heute, end: heute)]);
    expect([
      a.kategorieId,
      a.notiz,
      a.uhrzeitVon,
      a.uhrzeitBis,
      a.verknuepfung,
    ], everyElement(isNull));
    expect(find.byType(AufgabeFormular), findsNothing);
  });

  testWidgets('über Datum gewählter Tag landet in der Aufgabe', (tester) async {
    final repository = FakeAufgabenRepository();
    await oeffne(tester, repository);
    await kopf(tester);
    final tag = DateTime(2026, 12, 15);

    await tippe(tester, key('pille-wann'));
    await tippe(tester, wahl('Datum'));
    await tippe(tester, find.byKey(ValueKey(tag)));
    await tippe(tester, find.text('ODER'));
    await tippe(tester, find.byTooltip('Übernehmen'));
    await tippe(tester, weiter);
    await tippe(tester, speichern);

    final a = repository.angelegt.single;
    expect(a.wann, Wann.datum);
    expect(a.tage, [DateTimeRange(start: tag, end: tag)]);
    expect(a.verknuepfung, isNull);
  });

  testWidgets('weniger Punkte gibt es erst über 1', (tester) async {
    await oeffne(tester, FakeAufgabenRepository());
    final weniger = find.byTooltip('weniger Punkte');
    expect(weniger, findsNothing);

    await tippe(tester, find.byTooltip('mehr Punkte'));
    expect(tester.widget<Text>(key('punkte-wert')).data, '2');

    await tippe(tester, weniger);
    expect(tester.widget<Text>(key('punkte-wert')).data, '1');
    expect(weniger, findsNothing);
  });

  testWidgets('Schalter Jede Person muss mitmachen setzt werModus alle', (
    tester,
  ) async {
    final repository = FakeAufgabenRepository();
    await oeffne(tester, repository);
    await heuteAusfuellen(tester);

    await tippe(tester, find.text('Jede gewählte Person muss mitmachen'));
    await tippe(tester, weiter);
    await tippe(tester, speichern);

    expect(repository.angelegt.single.werModus, WerModus.alle);
  });

  testWidgets('bei nur einer Person fällt der Schalter weg und zählt nicht', (
    tester,
  ) async {
    final repository = FakeAufgabenRepository();
    await oeffne(tester, repository);
    await heuteAusfuellen(tester);
    await tippe(tester, find.text('Jede gewählte Person muss mitmachen'));

    await tippe(tester, filter('Bea'));
    expect(find.byType(SwitchListTile), findsNothing);
    await tippe(tester, weiter);
    await tippe(tester, speichern);

    final a = repository.angelegt.single;
    expect(a.nutzer, ['u2']);
    expect(a.werModus, WerModus.einer);
  });

  testWidgets('Kategorie, Uhrzeit, Notiz und Wichtig landen in der Aufgabe', (
    tester,
  ) async {
    final repository = FakeAufgabenRepository();
    await oeffne(tester, repository);
    await heuteAusfuellen(tester);

    await tippe(tester, find.byTooltip('Wichtig'));
    await tippe(tester, key('pille-kategorie'));
    await tippe(tester, wahl('🍳 Küche'));
    await tippe(tester, key('pille-uhrzeit'));
    await tippe(tester, key('uhrzeit-von'));
    await tippe(tester, find.text('OK'));
    await tippe(tester, key('uhrzeit-bis'));
    await tippe(tester, find.text('OK'));
    await tippe(tester, key('pille-notiz'));
    await schreibe(tester, 'aufgabe-notiz', 'unter dem Tisch');
    await tippe(tester, weiter);
    await tippe(tester, speichern);

    final a = repository.angelegt.single;
    expect(
      (a.wichtig, a.kategorieId, a.notiz),
      (true, 'k1', 'unter dem Tisch'),
    );
    expect(a.uhrzeitVon, const TimeOfDay(hour: 17, minute: 0));
    expect(a.uhrzeitBis, const TimeOfDay(hour: 18, minute: 0));
  });

  testWidgets(
    'Neu anlegen legt keine Neuigkeit an, auch mit Wichtig und Notiz',
    (tester) async {
      final news = FakeNeuigkeitenRepository();
      await oeffne(tester, FakeAufgabenRepository(), neuigkeiten: news);
      await heuteAusfuellen(tester);

      await tippe(tester, find.byTooltip('Wichtig'));
      await tippe(tester, key('pille-notiz'));
      await schreibe(tester, 'aufgabe-notiz', 'unter dem Tisch');
      await tippe(tester, weiter);
      await tippe(tester, speichern);

      expect(find.byType(AufgabeFormular), findsNothing);
      expect(news.angelegt, isEmpty);
    },
  );

  testWidgets('Fehler beim Speichern erscheint, Eingaben bleiben', (
    tester,
  ) async {
    await oeffne(
      tester,
      FakeAufgabenRepository(error: const NetworkException('Kaputt')),
    );
    await heuteAusfuellen(tester);

    await tippe(tester, weiter);
    await tippe(tester, speichern);

    expect(
      find.text(
        'Keine Verbindung zum Server. Bitte Internet prüfen und erneut versuchen.',
      ),
      findsOneWidget,
    );
    expect(find.byType(AufgabeFormular), findsOneWidget);

    await tippe(tester, find.widgetWithText(TextButton, 'Zurück'));
    expect(find.widgetWithText(TextField, 'Fegen'), findsOneWidget);
  });

  group('Vorlagen', () {
    // Alles gesetzt, auch Termin und Wiederholen, das nicht mitkommen darf.
    final vorlage = Aufgabe(
      id: 'v1',
      householdId: 'a',
      emoji: '🍳',
      titel: 'Küche wischen',
      art: Art.wiederkehrend,
      wichtig: true,
      kategorieId: 'k1',
      punkte: 3,
      nutzer: const ['u2', 'u3'],
      werModus: WerModus.alle,
      notiz: 'unter dem Tisch',
      wann: Wann.morgen,
      uhrzeitVon: const TimeOfDay(hour: 17, minute: 0),
      uhrzeitBis: const TimeOfDay(hour: 18, minute: 0),
      rhythmusAnzahl: 1,
      rhythmusEinheit: RhythmusEinheit.wochen,
    );
    final zeile = key('vorlage-Küche wischen');

    String text(WidgetTester tester, String name) =>
        tester.widget<TextField>(key(name)).controller!.text;

    Future<void> uebernehme(WidgetTester tester) async {
      await schreibe(tester, 'aufgabe-name', 'Kü');
      await tippe(tester, zeile);
    }

    testWidgets('ein Zeichen im Namen zeigt keine Liste', (tester) async {
      await oeffne(tester, FakeAufgabenRepository(vorlagenListe: [vorlage]));

      await schreibe(tester, 'aufgabe-name', 'K');

      expect(key('vorlagen-liste'), findsNothing);
    });

    testWidgets('zwei Zeichen im Namen zeigen die Liste', (tester) async {
      await oeffne(tester, FakeAufgabenRepository(vorlagenListe: [vorlage]));

      await schreibe(tester, 'aufgabe-name', 'Kü');

      expect(key('vorlagen-liste'), findsOneWidget);
      expect(zeile, findsOneWidget);
    });

    testWidgets('Antippen übernimmt Name, Emoji, wichtig und Punkte', (
      tester,
    ) async {
      await oeffne(tester, FakeAufgabenRepository(vorlagenListe: [vorlage]));

      await uebernehme(tester);

      expect(text(tester, 'aufgabe-name'), 'Küche wischen');
      expect(text(tester, 'aufgabe-emoji'), '🍳');
      expect(tester.widget<Text>(key('punkte-wert')).data, '3');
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
    });

    testWidgets('Antippen übernimmt Kategorie, Wer, Modus und Notiz', (
      tester,
    ) async {
      await oeffne(tester, FakeAufgabenRepository(vorlagenListe: [vorlage]));

      await uebernehme(tester);

      expect(find.widgetWithText(ActionChip, '🍳 Küche'), findsOneWidget);
      expect(tester.widget<FilterChip>(filter('Bea')).selected, isTrue);
      expect(tester.widget<FilterChip>(filter('Cem')).selected, isTrue);
      expect(tester.widget<FilterChip>(filter('alex')).selected, isFalse);
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isTrue,
      );
      await tippe(tester, key('pille-notiz'));
      expect(text(tester, 'aufgabe-notiz'), 'unter dem Tisch');
    });

    testWidgets('Wann, Uhrzeit und Wiederholen bleiben leer, Haken gesperrt', (
      tester,
    ) async {
      await oeffne(tester, FakeAufgabenRepository(vorlagenListe: [vorlage]));

      await uebernehme(tester);

      expect(find.widgetWithText(ActionChip, 'Wann'), findsOneWidget);
      expect(find.widgetWithText(ActionChip, 'Uhrzeit'), findsOneWidget);
      expect(find.widgetWithText(ActionChip, 'einmalig'), findsOneWidget);
      expect(aktiv(tester), isFalse);
    });

    testWidgets('nach der Übernahme ist die Liste zu', (tester) async {
      await oeffne(tester, FakeAufgabenRepository(vorlagenListe: [vorlage]));

      await uebernehme(tester);

      expect(key('vorlagen-liste'), findsNothing);
    });

    testWidgets('erneutes Tippen im Namen öffnet die Liste wieder', (
      tester,
    ) async {
      await oeffne(tester, FakeAufgabenRepository(vorlagenListe: [vorlage]));
      await uebernehme(tester);

      await schreibe(tester, 'aufgabe-name', 'Kü');

      expect(key('vorlagen-liste'), findsOneWidget);
    });

    testWidgets('Speichern nach Vorlage legt eine neue Aufgabe an', (
      tester,
    ) async {
      final repository = FakeAufgabenRepository(vorlagenListe: [vorlage]);
      await oeffne(tester, repository);
      await uebernehme(tester);
      await tippe(tester, key('pille-wann'));
      await tippe(tester, wahl('Heute'));

      await tippe(tester, weiter);
      await tippe(tester, speichern);

      final a = repository.angelegt.single;
      expect(a.id, isNull);
      expect(
        (a.titel, a.emoji, a.wichtig, a.punkte),
        ('Küche wischen', '🍳', true, 3),
      );
      expect(
        (a.kategorieId, a.notiz, a.werModus),
        ('k1', 'unter dem Tisch', WerModus.alle),
      );
      expect(a.nutzer.toSet(), {'u2', 'u3'});
      expect((a.art, a.wann), (Art.einmalig, Wann.heute));
      expect([
        a.uhrzeitVon,
        a.uhrzeitBis,
        a.rhythmusAnzahl,
      ], everyElement(isNull));
    });

    testWidgets('gelöschte Kategorie der Vorlage wird nicht übernommen', (
      tester,
    ) async {
      final repository = FakeAufgabenRepository(vorlagenListe: [vorlage]);
      await oeffne(
        tester,
        repository,
        kategorien: FakeKategorienRepository(kategorien: [bad]),
      );
      await uebernehme(tester);
      await tippe(tester, key('pille-wann'));
      await tippe(tester, wahl('Heute'));

      await tippe(tester, weiter);
      await tippe(tester, speichern);

      expect(repository.angelegt.single.kategorieId, isNull);
    });

    testWidgets('ausgetretene Personen werden beim Übernehmen weggelassen', (
      tester,
    ) async {
      final mitGast = Aufgabe(
        householdId: 'a',
        emoji: '🍳',
        titel: 'Küche wischen',
        art: Art.einmalig,
        nutzer: const ['u2', 'u9'],
      );
      final repository = FakeAufgabenRepository(vorlagenListe: [mitGast]);
      await oeffne(tester, repository);
      await uebernehme(tester);
      await tippe(tester, key('pille-wann'));
      await tippe(tester, wahl('Heute'));

      await tippe(tester, weiter);
      await tippe(tester, speichern);

      expect(repository.angelegt.single.nutzer, ['u2']);
    });
  });

  group('Pflichtfeld-Hinweis', () {
    final fehlt = find.byKey(const ValueKey('aufgabe-fehlt'));
    Future<void> tippeWeiter(WidgetTester tester) async {
      await tester.ensureVisible(weiter);
      await tester.pumpAndSettle();
      await tester.tap(weiter, warnIfMissed: false);
      await tester.pumpAndSettle();
    }

    bool hatFehler(WidgetTester tester, String k) =>
        tester.widget<TextField>(key(k)).decoration!.errorText != null;

    testWidgets('leerer Tipp auf Weiter nennt Emoji, Name und Wann', (
      tester,
    ) async {
      await oeffne(tester, FakeAufgabenRepository());
      await tippeWeiter(tester);

      expect(find.text('Es fehlt: Emoji, Name, Wann'), findsOneWidget);
      expect(find.byType(AufgabeZusammenfassung), findsNothing);
    });

    testWidgets('fehlt nur das Emoji, wird nur es genannt und umrahmt', (
      tester,
    ) async {
      await oeffne(tester, FakeAufgabenRepository());
      await schreibe(tester, 'aufgabe-name', 'Fegen');
      await tippe(tester, key('pille-wann'));
      await tippe(tester, wahl('Heute'));
      await tippeWeiter(tester);

      expect(find.text('Es fehlt: Emoji'), findsOneWidget);
      expect(hatFehler(tester, 'aufgabe-emoji'), isTrue);
      expect(hatFehler(tester, 'aufgabe-name'), isFalse);
    });

    testWidgets('fehlt nur Wann, wird nur Wann genannt', (tester) async {
      await oeffne(tester, FakeAufgabenRepository());
      await kopf(tester);
      await tippeWeiter(tester);

      expect(find.text('Es fehlt: Wann'), findsOneWidget);
    });

    testWidgets('vor dem ersten Tipp ist kein Hinweis sichtbar', (
      tester,
    ) async {
      await oeffne(tester, FakeAufgabenRepository());

      expect(fehlt, findsNothing);
    });

    testWidgets('Hinweis wird beim Ausfüllen kürzer', (tester) async {
      await oeffne(tester, FakeAufgabenRepository());
      await tippeWeiter(tester);
      await schreibe(tester, 'aufgabe-emoji', '🧹');

      expect(find.text('Es fehlt: Name, Wann'), findsOneWidget);
    });

    testWidgets('vollständig: Weiter aktiv und kein Hinweis', (tester) async {
      await oeffne(tester, FakeAufgabenRepository());
      await heuteAusfuellen(tester);

      expect(aktiv(tester), isTrue);
      expect(fehlt, findsNothing);
    });
  });
}
