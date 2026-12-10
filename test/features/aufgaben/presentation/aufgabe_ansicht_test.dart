import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/app/router/app_router.dart';
import 'package:scrubbit/app/router/routes.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/aufgaben/termin.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_repository.dart';
import 'package:scrubbit/core/household/household_repository.dart';
import 'package:scrubbit/core/kategorien/kategorien_repository.dart';
import 'package:scrubbit/core/modus/modus_provider.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';
import 'package:scrubbit/core/punkte/punkte_repository.dart';
import 'package:scrubbit/core/widgets/bild_knopf.dart';
import 'package:scrubbit/features/aufgaben/presentation/aufgabe_ansicht.dart';

import '../../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../../core/erledigungen/fake_erledigungen_repository.dart';
import '../../../core/household/fake_household_repository.dart';
import '../../../core/kategorien/fake_kategorien_repository.dart';
import '../../../core/nutzer/fake_members_repository.dart';
import '../../../core/punkte/fake_punkte_repository.dart';
import '../../../test_app.dart';

void main() {
  final jetzt = DateTime(2026, 12, 7, 10);

  // alex (u1) ist eingetragen, Bea und Cem nicht.
  const aufgabe = Aufgabe(
    id: 't1',
    householdId: 'a',
    emoji: '🧹',
    titel: 'Fegen',
    art: Art.einmalig,
    punkte: 2,
    nutzer: ['u1'],
    notiz: 'unter dem Tisch',
  );
  final termin = Termin(
    spalte: Spalte.heute,
    tage: [
      DateTimeRange(start: DateTime(2026, 12, 7), end: DateTime(2026, 12, 7)),
    ],
  );

  late FakeErledigungenRepository repo;
  late bool pinAntwort;
  late int pinAufrufe;
  late Future<AbhakErgebnis?> ergebnis;
  var ergebnisFertig = false;

  Future<void> oeffne(
    WidgetTester tester, {
    Aufgabe a = aufgabe,
    Termin? t,
    bool kind = false,
    FakeErledigungenRepository? erledigungen,
    bool pin = true,
  }) async {
    repo = erledigungen ?? FakeErledigungenRepository();
    pinAntwort = pin;
    pinAufrufe = 0;
    ergebnisFertig = false;
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      await buildTestApp(
        overrides: [
          uhrProvider.overrideWithValue(() => jetzt),
          householdRepositoryProvider.overrideWithValue(
            FakeHouseholdRepository([anna]),
          ),
          membersRepositoryProvider.overrideWithValue(FakeMembersRepository()),
          kategorienRepositoryProvider.overrideWithValue(
            FakeKategorienRepository(),
          ),
          aufgabenRepositoryProvider.overrideWithValue(
            FakeAufgabenRepository(aufgaben: [a]),
          ),
          punkteRepositoryProvider.overrideWithValue(FakePunkteRepository()),
          erledigungenRepositoryProvider.overrideWithValue(repo),
        ],
      ),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(Scaffold).first);
    if (kind) {
      await ProviderScope.containerOf(
        context,
      ).read(modusProvider.notifier).sperren();
      await tester.pumpAndSettle();
    }
    ergebnis = showAufgabe(
      context,
      a,
      t ?? termin,
      pinAbfrage: (_) async {
        pinAufrufe++;
        return pinAntwort;
      },
    );
    unawaited(ergebnis.whenComplete(() => ergebnisFertig = true));
    await tester.pumpAndSettle();
  }

  final ansicht = find.byType(AufgabeAnsicht);
  Finder im(Finder f) => find.descendant(of: ansicht, matching: f);
  Finder person(String name) => im(find.text(name));
  final haken = im(
    find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName == 'assets/knoepfe/done-haken.png',
    ),
  );
  final geschafft = find.byWidgetPredicate(
    (w) => w is BildKnopf && w.label == 'Geschafft!',
  );
  bool geschafftAktiv(WidgetTester tester) =>
      tester.widget<BildKnopf>(geschafft).onTap != null;

  Future<void> tippe(WidgetTester tester, Finder ziel) async {
    await tester.ensureVisible(ziel);
    await tester.pumpAndSettle();
    await tester.tap(ziel);
    await tester.pumpAndSettle();
  }

  double deckkraft(WidgetTester tester, String name) => tester
      .widget<Opacity>(
        find.ancestor(of: person(name), matching: find.byType(Opacity)).first,
      )
      .opacity;

  group('Wer hat’s erledigt', () {
    testWidgets('Geschafft! ist ohne Auswahl deaktiviert', (tester) async {
      await oeffne(tester);

      expect(geschafftAktiv(tester), isFalse);
    });

    testWidgets('Geschafft! ist mit einer gewählten Person aktiv', (
      tester,
    ) async {
      await oeffne(tester);

      await tippe(tester, person('alex'));

      expect(geschafftAktiv(tester), isTrue);
    });

    testWidgets('mehrere Personen sind zugleich wählbar und abwählbar', (
      tester,
    ) async {
      await oeffne(tester);

      await tippe(tester, person('alex'));
      await tippe(tester, person('Bea'));
      expect(haken, findsNWidgets(2));

      await tippe(tester, person('alex'));
      expect(haken, findsOneWidget);
    });

    testWidgets('nicht eingetragene Personen sind ausgegraut', (tester) async {
      await oeffne(tester);

      expect(deckkraft(tester, 'Bea'), 0.5);
      expect(deckkraft(tester, 'alex'), isNot(0.5));
    });

    testWidgets('ausgegraute Personen sind trotzdem wählbar', (tester) async {
      await oeffne(tester);

      await tippe(tester, person('Bea'));

      expect(haken, findsOneWidget);
      expect(geschafftAktiv(tester), isTrue);
    });
  });

  group('Punkte', () {
    testWidgets('Eltern: Plus erhöht und zeigt Hinweis mit altem Wert', (
      tester,
    ) async {
      await oeffne(tester);

      await tippe(tester, find.byTooltip('mehr Punkte'));

      expect(im(find.text('3')), findsOneWidget);
      expect(im(find.text('nur dieses Mal · sonst 2')), findsOneWidget);
    });

    testWidgets('Eltern: Minus geht nicht unter 1', (tester) async {
      await oeffne(tester);

      await tippe(tester, find.byTooltip('weniger Punkte'));
      await tippe(tester, find.byTooltip('weniger Punkte'));

      expect(im(find.text('1')), findsOneWidget);
      expect(im(find.text('Punkt')), findsOneWidget);
      expect(im(find.text('nur dieses Mal · sonst 2')), findsOneWidget);
    });

    testWidgets('Kind: Pille ist ein Knopf mit Schloss, ohne Plus und Minus', (
      tester,
    ) async {
      await oeffne(tester, kind: true);

      expect(
        find.byTooltip('Punkte ändern – Eltern-PIN nötig'),
        findsOneWidget,
      );
      expect(find.byTooltip('mehr Punkte'), findsNothing);
      expect(find.byTooltip('weniger Punkte'), findsNothing);
    });

    testWidgets('Kind: PIN bestätigt zeigt Plus und Minus ohne Schloss', (
      tester,
    ) async {
      await oeffne(tester, kind: true);

      await tippe(tester, find.byTooltip('Punkte ändern – Eltern-PIN nötig'));

      expect(pinAufrufe, 1);
      expect(find.byTooltip('mehr Punkte'), findsOneWidget);
      expect(find.byTooltip('weniger Punkte'), findsOneWidget);
      expect(find.byTooltip('Punkte ändern – Eltern-PIN nötig'), findsNothing);
    });

    testWidgets('Kind: PIN abgelehnt ändert nichts', (tester) async {
      await oeffne(tester, kind: true, pin: false);

      await tippe(tester, find.byTooltip('Punkte ändern – Eltern-PIN nötig'));

      expect(pinAufrufe, 1);
      expect(find.byTooltip('mehr Punkte'), findsNothing);
      expect(
        find.byTooltip('Punkte ändern – Eltern-PIN nötig'),
        findsOneWidget,
      );
    });
  });

  group('Notiz und Zeit', () {
    testWidgets('Eltern: Notiz per Stift ändern geht ins Repository', (
      tester,
    ) async {
      await oeffne(tester);

      await tippe(tester, find.byTooltip('Notiz ändern'));
      await tester.enterText(im(find.byType(TextField)), 'nur Flur');
      await tippe(tester, im(find.text('Fertig')));
      expect(im(find.text('Nur für dieses Mal geändert')), findsOneWidget);

      await tippe(tester, person('alex'));
      await tippe(tester, geschafft);

      expect(repo.abgehakt.single.notiz, 'nur Flur');
    });

    testWidgets('Kind: Notiz ist nur lesbar, kein Stift', (tester) async {
      await oeffne(tester, kind: true);

      expect(im(find.text('unter dem Tisch')), findsOneWidget);
      expect(find.byTooltip('Notiz ändern'), findsNothing);
    });

    testWidgets('Zeit-Schnellwahl vor 1 Std geht ins Repository', (
      tester,
    ) async {
      await oeffne(tester);

      await tippe(tester, im(find.text('jetzt (10:00)')));
      await tippe(tester, find.text('vor 1 Std'));
      await tippe(tester, person('alex'));
      await tippe(tester, geschafft);

      expect(repo.abgehakt.single.erledigtAm, DateTime(2026, 12, 7, 9));
    });
  });

  group('UND/ODER beim Abhaken', () {
    DateTimeRange tag(int t) =>
        DateTimeRange(start: DateTime(2026, 12, t), end: DateTime(2026, 12, t));
    Termin mitTagen(Verknuepfung v, List<DateTimeRange> tage) =>
        Termin(spalte: Spalte.woche, tage: tage, verknuepfung: v);

    testWidgets('UND schreibt nur den ersten Tag, mindestens heute', (
      tester,
    ) async {
      await oeffne(tester, t: mitTagen(Verknuepfung.und, [tag(9), tag(11)]));
      await tippe(tester, person('alex'));
      await tippe(tester, geschafft);
      expect(repo.abgehakt.single.geplant, tag(9));
    });

    testWidgets('UND: Spanne ab gestern zählt ab heute', (tester) async {
      await oeffne(
        tester,
        t: mitTagen(Verknuepfung.und, [
          DateTimeRange(
            start: DateTime(2026, 12, 5),
            end: DateTime(2026, 12, 9),
          ),
        ]),
      );
      await tippe(tester, person('alex'));
      await tippe(tester, geschafft);
      expect(repo.abgehakt.single.geplant, tag(7));
    });

    testWidgets('ODER schreibt die ganze Spanne wie bisher', (tester) async {
      await oeffne(tester, t: mitTagen(Verknuepfung.oder, [tag(9), tag(11)]));
      await tippe(tester, person('alex'));
      await tippe(tester, geschafft);
      expect(
        repo.abgehakt.single.geplant,
        DateTimeRange(
          start: DateTime(2026, 12, 9),
          end: DateTime(2026, 12, 11),
        ),
      );
    });
  });

  group('verpasst', () {
    // jetzt = 7.12.2026; gestern = 6.12.
    DateTimeRange tag(int t) =>
        DateTimeRange(start: DateTime(2026, 12, t), end: DateTime(2026, 12, t));
    Termin verpasst(int t, {Verknuepfung? v}) => Termin(
      spalte: Spalte.heute,
      tage: [tag(t)],
      von: DateTime(2026, 12, t),
      verknuepfung: v,
      verpasst: true,
    );

    testWidgets('verpasster Termin zeigt die rote Wann-Zeile', (tester) async {
      await oeffne(tester, t: verpasst(6));

      expect(im(find.byKey(const Key('verpasstWann'))), findsOneWidget);
    });

    testWidgets('normaler Termin hat keine rote Wann-Zeile', (tester) async {
      await oeffne(tester);

      expect(find.byKey(const Key('verpasstWann')), findsNothing);
    });

    testWidgets('Abhaken eines verpassten Termins schreibt geplant = gestern', (
      tester,
    ) async {
      await oeffne(tester, t: verpasst(6));
      await tippe(tester, person('alex'));
      await tippe(tester, geschafft);

      expect(repo.abgehakt.single.geplant, tag(6));
    });

    testWidgets('Abhaken eines verpassten UND-Tags schreibt dessen Tag', (
      tester,
    ) async {
      await oeffne(tester, t: verpasst(5, v: Verknuepfung.und));
      await tippe(tester, person('alex'));
      await tippe(tester, geschafft);

      expect(repo.abgehakt.single.geplant, tag(5));
    });
  });

  group('Geschafft!', () {
    testWidgets('schreibt wer, Punkte und Zeit und schließt mit Ergebnis', (
      tester,
    ) async {
      await oeffne(tester);
      await tippe(tester, find.byTooltip('mehr Punkte'));
      await tippe(tester, person('alex'));
      await tippe(tester, person('Bea'));

      await tippe(tester, geschafft);

      final e = repo.abgehakt.single;
      expect(e.householdId, 'a');
      expect(e.aufgabeId, 't1');
      expect(e.wer, ['u1', 'u2']);
      expect(e.punkte, 3);
      expect(e.erledigtAm, jetzt);
      expect(e.geplant, termin.tage.single);
      expect(ansicht, findsNothing);
      final ergebnisWert = (await ergebnis)!;
      expect(ergebnisWert.punkte, 3);
      expect(ergebnisWert.wer.map((m) => m.userId), ['u1', 'u2']);
    });

    testWidgets('zeigt danach die Feier mit Name und Punkten je Person', (
      tester,
    ) async {
      await oeffne(tester);
      await tippe(tester, person('alex'));
      await tippe(tester, person('Bea'));

      await tester.ensureVisible(geschafft);
      await tester.pumpAndSettle();
      // Kein pumpAndSettle danach: Es liefe durch die 2,5 s der Feier.
      await tester.tap(geschafft);

      // Die Feier kommt, sobald die Ansicht fertig geschlossen ist.
      for (var i = 0; i < 40 && find.text('+2').evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(find.text('+2'), findsNWidgets(2));
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    });

    testWidgets('Fehler zeigt SnackBar und die Ansicht bleibt offen', (
      tester,
    ) async {
      await oeffne(
        tester,
        erledigungen: FakeErledigungenRepository(
          error: const NetworkException('Kaputt'),
        ),
      );
      await tippe(tester, person('alex'));

      await tippe(tester, geschafft);

      expect(
        find.widgetWithText(
          SnackBar,
          'Keine Verbindung zum Server. Bitte Internet prüfen und erneut versuchen.',
        ),
        findsOneWidget,
      );
      expect(ansicht, findsOneWidget);
      expect(ergebnisFertig, isFalse);
    });
  });

  group('Bearbeiten', () {
    testWidgets(
      'Eltern: Bearbeiten schließt die Ansicht und öffnet das Formular',
      (tester) async {
        await oeffne(tester);

        await tippe(tester, im(find.text('Bearbeiten')));

        expect(ansicht, findsNothing);
        expect(
          find.byWidgetPredicate(
            (w) => w is BildKnopf && w.label == 'Speichern',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('Eltern: Verschieben-Knopf ist neben Bearbeiten sichtbar', (
      tester,
    ) async {
      await oeffne(tester);

      expect(im(find.text('Verschieben')), findsOneWidget);
      expect(im(find.text('Bearbeiten')), findsOneWidget);
    });

    testWidgets('Kind: weder Bearbeiten noch Verschieben', (tester) async {
      await oeffne(tester, kind: true);

      expect(find.text('Bearbeiten'), findsNothing);
      expect(find.text('Verschieben'), findsNothing);
    });
  });

  group('Im Kalender zeigen', () {
    final knopf = find.byTooltip('Im Kalender zeigen');

    testWidgets('Eltern: Knopf Im Kalender zeigen ist da', (tester) async {
      await oeffne(tester);

      expect(im(knopf), findsOneWidget);
      expect(im(find.byIcon(Icons.calendar_month_rounded)), findsOneWidget);
    });

    testWidgets('Kind: Knopf Im Kalender zeigen ist da', (tester) async {
      await oeffne(tester, kind: true);

      expect(im(knopf), findsOneWidget);
    });

    testWidgets('Knopf schließt die Ansicht und öffnet Kalender mit ?aufgabe', (
      tester,
    ) async {
      await oeffne(tester);

      await tippe(tester, im(knopf));

      expect(ansicht, findsNothing);
      final router = ProviderScope.containerOf(
        tester.element(find.byType(Scaffold).first),
      ).read(routerProvider);
      final uri = router.routeInformationProvider.value.uri;
      expect(uri.path, AppRoute.kalender.path);
      expect(uri.queryParameters['aufgabe'], 't1');
    });
  });
}
