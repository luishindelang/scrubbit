import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/app/app.dart';
import 'package:scrubbit/app/router/routes.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_repository.dart';
import 'package:scrubbit/core/erledigungen/verlauf.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/kategorien/kategorien_repository.dart';
import 'package:scrubbit/core/modus/modus_provider.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';
import 'package:scrubbit/features/uebersicht/presentation/punkte_grafik.dart';
import 'package:scrubbit/features/uebersicht/presentation/uebersicht_screen.dart';
import 'package:scrubbit/features/uebersicht/presentation/verlauf_liste.dart';
import 'package:scrubbit/features/aufgaben/presentation/aufgabe_ansicht.dart';

import '../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../core/erledigungen/fake_erledigungen_repository.dart';
import '../../core/household/fake_household_repository.dart';
import '../../core/kategorien/fake_kategorien_repository.dart';
import '../../core/nutzer/fake_members_repository.dart';
import '../../test_app.dart';

void main() {
  const tablet = Size(1440, 960);
  const handy = Size(390, 844);

  Aufgabe wdh(
    String titel, {
    String? kategorie,
    int anzahl = 1,
    RhythmusEinheit einheit = RhythmusEinheit.tage,
    List<int> wochentage = const [],
    TimeOfDay? von,
    bool geloescht = false,
  }) => Aufgabe(
    householdId: 'a',
    emoji: '🧹',
    titel: titel,
    art: Art.wiederkehrend,
    kategorieId: kategorie,
    rhythmusAnzahl: anzahl,
    rhythmusEinheit: einheit,
    wochentage: wochentage,
    uhrzeitVon: von,
    geloescht: geloescht,
  );

  final aufgaben = [
    wdh(
      'Fegen',
      kategorie: 'k1',
      anzahl: 2,
      einheit: RhythmusEinheit.wochen,
      wochentage: [1, 4],
    ),
    wdh('Spülen', kategorie: 'k1', von: const TimeOfDay(hour: 19, minute: 30)),
    wdh('Wannenputz', kategorie: 'k2'),
    wdh('Blumen'),
    wdh('Altes', geloescht: true),
    Aufgabe(householdId: 'a', emoji: '🛒', titel: 'Einmal', art: Art.einmalig),
  ];

  Future<void> pump(
    WidgetTester tester, {
    Size size = tablet,
    List<Aufgabe>? liste,
    bool kind = false,
    List<VerlaufEintrag> verlauf = const [],
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      await buildTestApp(
        initialLocation: AppRoute.uebersicht.path,
        overrides: [
          currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
          aufgabenRepositoryProvider.overrideWithValue(
            FakeAufgabenRepository(aufgaben: liste ?? aufgaben),
          ),
          kategorienRepositoryProvider.overrideWithValue(
            FakeKategorienRepository(),
          ),
          membersRepositoryProvider.overrideWithValue(FakeMembersRepository()),
          erledigungenRepositoryProvider.overrideWithValue(
            FakeErledigungenRepository(verlaufEintraege: verlauf),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    if (kind) {
      final container = ProviderScope.containerOf(
        tester.element(find.byType(App)),
      );
      await container.read(modusProvider.notifier).sperren();
      await tester.pumpAndSettle();
    }
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  group('Kopf und Aufbau', () {
    testWidgets('Handy: Titel „Übersicht“ voll lesbar', (tester) async {
      await pump(tester, size: handy);
      final titel = find.text('Übersicht');
      expect(titel, findsOneWidget);
      expect(tester.takeException(), isNull);
      final render = tester.renderObject<RenderParagraph>(titel);
      expect(render.didExceedMaxLines, isFalse);
      // Titel liegt links von Kalender- und Nutzer-Knopf, nichts überlappt.
      expect(
        tester.getTopRight(titel).dx,
        lessThanOrEqualTo(tester.getTopLeft(find.byTooltip('Kalender')).dx),
      );
    });

    testWidgets('Tablet: beide Spalten, Plätze und Liste sichtbar', (
      tester,
    ) async {
      await pump(tester);
      expect(find.byType(PunkteGrafik), findsOneWidget);
      expect(find.byType(VerlaufListe), findsOneWidget);
      expect(find.text('Fegen'), findsOneWidget);
    });

    testWidgets('Eltern sehen Nutzer-Knopf, Kinder nicht', (tester) async {
      await pump(tester);
      expect(find.byTooltip('Nutzer-Einstellungen'), findsOneWidget);
      await pump(tester, kind: true);
      expect(find.byTooltip('Nutzer-Einstellungen'), findsNothing);
      expect(find.byTooltip('Neue wiederkehrende Aufgabe'), findsNothing);
      expect(find.text('Kategorien'), findsNothing);
    });

    testWidgets('Kachel führt zu den Gutscheinen', (tester) async {
      await pump(tester);
      await tap(tester, find.text('Gutscheine einlösen'));
      expect(find.widgetWithText(AppBar, 'Gutscheine'), findsOneWidget);
    });

    testWidgets('Home-Knopf führt zum Start', (tester) async {
      await pump(tester);
      await tap(tester, find.byTooltip('Start'));
      expect(find.widgetWithText(AppBar, 'Start'), findsOneWidget);
    });
  });

  group('Verlauf-Eintrag', () {
    final gegossen = [
      VerlaufEintrag(
        art: VerlaufArt.erledigung,
        id: 'c1',
        personen: const ['u1'],
        punkte: 3,
        zeit: DateTime(2026, 7, 20, 15, 20),
        aufgabeId: 't9',
        titel: 'Gießen',
        emoji: '🌱',
      ),
    ];

    for (final (name, size) in [('Tablet', tablet), ('Handy', handy)]) {
      testWidgets('$name: Tipp auf einen Eintrag öffnet das Fenster', (
        tester,
      ) async {
        await pump(tester, size: size, liste: const [], verlauf: gegossen);
        expect(find.textContaining('Erledigt:'), findsNothing);

        await tap(tester, find.text('Gießen'));

        expect(find.text('Erledigt: Mo, 20.07. um 15:20'), findsOneWidget);
      });
    }
  });

  group('Wiederkehrend', () {
    testWidgets('zeigt nur wiederkehrende, nicht gelöschte Aufgaben', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text('Fegen'), findsOneWidget);
      expect(find.text('Altes'), findsNothing);
      expect(find.text('Einmal'), findsNothing);
    });

    testWidgets('gruppiert nach Kategorie, ohne Kategorie zuletzt', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text('🍳 Küche'), findsWidgets);
      expect(find.text('🛁 Bad'), findsWidgets);
      expect(find.text('Ohne Kategorie'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Blumen')).dy,
        greaterThan(tester.getTopLeft(find.text('Wannenputz')).dy),
      );
    });

    testWidgets(
      'Handy: Überschrift bricht nicht um, Uhrzeit-Pille bleibt sichtbar',
      (tester) async {
        await pump(
          tester,
          size: handy,
          liste: [
            Aufgabe(
              householdId: 'a',
              emoji: '🧹',
              titel: 'Fegen',
              art: Art.wiederkehrend,
              rhythmusAnzahl: 2,
              rhythmusEinheit: RhythmusEinheit.wochen,
              wochentage: const [1, 4],
              abAbhaken: true,
              uhrzeitVon: const TimeOfDay(hour: 19, minute: 30),
            ),
          ],
        );
        await tap(tester, find.text('Wiederkehrend'));
        final titel = find.text('Wiederkehrend').last;
        expect(
          tester.renderObject<RenderParagraph>(titel).size.height,
          lessThan(40),
        );
        expect(tester.takeException(), isNull);
        for (final f in [
          find.textContaining('ab dem Abhaken'),
          find.text('19:30 Uhr'),
        ]) {
          expect(f, findsOneWidget);
          expect(tester.getRect(f).right, lessThanOrEqualTo(390));
        }
      },
    );

    testWidgets('Pillen zeigen Rhythmus, Wochentage und Uhrzeit', (
      tester,
    ) async {
      await pump(tester);
      expect(find.textContaining('alle 2 Wochen · '), findsOneWidget);
      expect(find.text('19:30 Uhr'), findsOneWidget);
    });

    testWidgets('Suche filtert, setzt Kategorie auf Alle, x leert', (
      tester,
    ) async {
      await pump(tester);
      await tap(tester, find.widgetWithText(ChoiceChip, '🛁 Bad'));
      expect(find.text('Fegen'), findsNothing);

      await tester.enterText(find.byType(TextField), 'feg');
      await tester.pumpAndSettle();
      expect(find.text('Fegen'), findsOneWidget);
      expect(find.text('Spülen'), findsNothing);

      await tap(tester, find.byTooltip('Suche löschen'));
      expect(find.text('Spülen'), findsOneWidget);
    });

    testWidgets('Tablet: lange Kategorie-Chips werden nicht abgeschnitten', (
      tester,
    ) async {
      await pump(tester, size: const Size(1100, 800));
      for (final t in ['🍳 Küche', '🛁 Bad', 'Kategorien']) {
        final r = tester.getRect(find.text(t).first);
        expect(r.right, lessThanOrEqualTo(550));
      }
    });

    testWidgets('Kategorie-Chip filtert', (tester) async {
      await pump(tester);
      await tap(tester, find.widgetWithText(ChoiceChip, '🛁 Bad'));
      expect(find.text('Wannenputz'), findsOneWidget);
      expect(find.text('Fegen'), findsNothing);
    });

    testWidgets('Chip Kategorien öffnet den Dialog (Eltern)', (tester) async {
      await pump(tester);
      await tap(tester, find.widgetWithText(ActionChip, 'Kategorien'));
      expect(find.text('Deine Kategorien'), findsOneWidget);
    });

    testWidgets('Plus öffnet das Formular mit Wiederholung', (tester) async {
      await pump(tester);
      await tap(tester, find.byTooltip('Neue wiederkehrende Aufgabe'));
      await tap(tester, find.byKey(const ValueKey('pille-wiederholen')));
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Wiederholen'))
            .selected,
        isTrue,
      );
    });

    testWidgets('Antippen öffnet die Aufgabe', (tester) async {
      await pump(tester);
      await tap(tester, find.text('Fegen'));
      expect(find.byType(AufgabeAnsicht), findsOneWidget);
    });

    testWidgets('ohne wiederkehrende Aufgaben steht ein Hinweis da', (
      tester,
    ) async {
      await pump(tester, liste: const []);
      expect(find.text('Keine wiederkehrenden Aufgaben'), findsOneWidget);
    });
  });

  group('Zurückholen', () {
    final geloescht = VerlaufEintrag(
      art: VerlaufArt.erledigung,
      personen: const ['u1'],
      punkte: 3,
      zeit: DateTime(2026, 12, 9, 8),
      aufgabeId: 't1',
      titel: 'Fegen',
      emoji: '🧹',
      geloescht: true,
    );

    Future<void> zeigeScreen(
      WidgetTester tester, {
      Future<void> Function(BuildContext, VerlaufEintrag)? zurueckholen,
      bool kind = false,
    }) async {
      await pump(tester, liste: const [], kind: kind, verlauf: [geloescht]);
      final context = tester.element(find.byType(Scaffold).first);
      // ignore: unawaited_futures
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => UebersichtScreen(zurueckholen: zurueckholen),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('Eltern tippen Zurückholen, Parameter bekommt den Eintrag', (
      tester,
    ) async {
      VerlaufEintrag? bekommen;
      await zeigeScreen(tester, zurueckholen: (_, e) async => bekommen = e);

      await tap(tester, find.text('Zurückholen'));

      expect(bekommen, geloescht);
    });

    testWidgets('Zurückholen ohne Parameter stürzt nicht ab', (tester) async {
      await zeigeScreen(tester);

      await tap(tester, find.text('Zurückholen'));

      expect(tester.takeException(), isNull);
    });

    testWidgets('Kinder-Modus zeigt kein Zurückholen', (tester) async {
      await zeigeScreen(tester, kind: true, zurueckholen: (_, _) async {});

      expect(find.text('Gelöscht – Punkte bleiben'), findsOneWidget);
      expect(find.text('Zurückholen'), findsNothing);
    });
  });
}
