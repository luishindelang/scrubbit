import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/core/l10n/l10n.dart';
import 'package:scrubbit/core/theme/theme.dart';
import 'package:scrubbit/core/widgets/bild_knopf.dart';
import 'package:scrubbit/core/widgets/scrubbit_kalender.dart';

void main() {
  DateTime dez(int tag) => DateTime(2026, 12, tag);
  DateTimeRange spanne(int von, int bis) =>
      DateTimeRange(start: dez(von), end: dez(bis));

  void flaeche(WidgetTester tester, Size groesse) {
    tester.view.physicalSize = groesse;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Widget app(Widget body) => MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('de'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: body),
  );

  /// Liefert alle über onGeaendert gemeldeten Auswahlen.
  Future<List<DatumsAuswahl>> zeigeKalender(
    WidgetTester tester, {
    DatumsAuswahl start = const DatumsAuswahl(),
    DateTime? ersterTag,
    bool blaettern = true,
  }) async {
    flaeche(tester, const Size(500, 1000));
    final meldungen = <DatumsAuswahl>[];
    var auswahl = start;
    await tester.pumpWidget(
      app(
        SingleChildScrollView(
          child: StatefulBuilder(
            builder: (context, setState) => ScrubbitKalender(
              auswahl: auswahl,
              heute: dez(8),
              ersterTag: ersterTag,
              blaettern: blaettern,
              onGeaendert: (neu) {
                meldungen.add(neu);
                setState(() => auswahl = neu);
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return meldungen;
  }

  /// Öffnet waehleDatum; die Liste bekommt das Ergebnis, sobald es da ist.
  Future<List<DatumsAuswahl?>> oeffne(
    WidgetTester tester, {
    DatumsAuswahl start = const DatumsAuswahl(),
    Size groesse = const Size(400, 1000),
  }) async {
    flaeche(tester, groesse);
    final ergebnisse = <DatumsAuswahl?>[];
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                ergebnisse.add(await waehleDatum(context, start: start)),
            child: const Text('öffnen'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('öffnen'));
    await tester.pumpAndSettle();
    return ergebnisse;
  }

  Future<void> tippe(WidgetTester tester, Finder ziel) async {
    await tester.tap(ziel);
    await tester.pumpAndSettle();
  }

  Future<void> tippeTag(WidgetTester tester, int tag) =>
      tippe(tester, find.byKey(ValueKey(dez(tag))));

  Future<void> zeitspanneAn(WidgetTester tester) =>
      tippe(tester, find.widgetWithText(FilterChip, 'Zeitspanne'));

  VoidCallback? haken(WidgetTester tester) =>
      tester.widget<BildKnopf>(find.byType(BildKnopf)).onTap;

  test('vollstaendig gilt erst mit Auswahl und UND/ODER', () {
    expect(
      [
        const DatumsAuswahl().vollstaendig,
        const DatumsAuswahl(verknuepfung: Verknuepfung.und).vollstaendig,
        DatumsAuswahl(tage: {dez(1)}).vollstaendig,
        DatumsAuswahl(
          tage: {dez(1)},
          verknuepfung: Verknuepfung.und,
        ).vollstaendig,
        DatumsAuswahl(
          spannen: [spanne(1, 3)],
          verknuepfung: Verknuepfung.oder,
        ).vollstaendig,
      ],
      [false, false, false, true, true],
    );
  });

  testWidgets('anfangs ist nichts gewählt und der Haken gesperrt', (
    tester,
  ) async {
    final meldungen = await zeigeKalender(tester);
    expect(meldungen, isEmpty);

    await tester.pumpWidget(const SizedBox());
    await oeffne(tester);
    expect(haken(tester), isNull);
  });

  testWidgets('Tag antippen wählt ihn, nochmal antippen entfernt ihn', (
    tester,
  ) async {
    final meldungen = await zeigeKalender(tester);

    await tippeTag(tester, 10);
    expect(meldungen.last.tage, {dez(10)});

    await tippeTag(tester, 10);
    expect(meldungen.last.tage, isEmpty);
  });

  testWidgets('Pfeile blättern den Monat, auch über den Jahreswechsel', (
    tester,
  ) async {
    await zeigeKalender(tester);
    expect(find.text('Dezember 2026'), findsOneWidget);

    await tippe(tester, find.byTooltip('Nächster Monat'));
    expect(find.text('Januar 2027'), findsOneWidget);

    await tippe(tester, find.byTooltip('Vorheriger Monat'));
    await tippe(tester, find.byTooltip('Vorheriger Monat'));
    expect(find.text('November 2026'), findsOneWidget);
  });

  testWidgets(
    'Zeitspanne: Anfang und Ende ergeben eine Spanne, auch rückwärts',
    (tester) async {
      final meldungen = await zeigeKalender(tester);
      await zeitspanneAn(tester);

      await tippeTag(tester, 3);
      await tippeTag(tester, 5);
      expect(meldungen.last.spannen, [spanne(3, 5)]);

      await tippeTag(tester, 20);
      await tippeTag(tester, 15);
      expect(meldungen.last.spannen.last, spanne(15, 20));
      expect(meldungen.last.tage, isEmpty);
    },
  );

  testWidgets('mehrere Spannen sind möglich', (tester) async {
    final meldungen = await zeigeKalender(tester);
    await zeitspanneAn(tester);

    for (final tag in [2, 4, 10, 12]) {
      await tippeTag(tester, tag);
    }

    expect(meldungen.last.spannen, [spanne(2, 4), spanne(10, 12)]);
  });

  testWidgets('Antippen einer Spanne entfernt nur diese', (tester) async {
    final meldungen = await zeigeKalender(
      tester,
      start: DatumsAuswahl(
        tage: {dez(24)},
        spannen: [spanne(2, 4), spanne(10, 12)],
        verknuepfung: Verknuepfung.oder,
      ),
    );
    await zeitspanneAn(tester);

    await tippeTag(tester, 11);

    expect(meldungen.last.spannen, [spanne(2, 4)]);
    expect(meldungen.last.tage, {dez(24)});
    expect(meldungen.last.verknuepfung, Verknuepfung.oder);
  });

  testWidgets('UND/ODER setzt die Verknüpfung', (tester) async {
    final meldungen = await zeigeKalender(tester);

    await tippe(tester, find.text('UND'));
    expect(meldungen.last.verknuepfung, Verknuepfung.und);

    await tippe(tester, find.text('ODER'));
    expect(meldungen.last.verknuepfung, Verknuepfung.oder);
  });

  testWidgets('Haken ist gesperrt bis vollstaendig und gibt dann die Auswahl', (
    tester,
  ) async {
    // Start mit Auswahl legt den sichtbaren Monat unabhängig von heute fest.
    final ergebnisse = await oeffne(
      tester,
      start: DatumsAuswahl(tage: {dez(10)}),
    );
    expect(find.text('Datum wählen'), findsOneWidget);
    expect(haken(tester), isNull);

    await tippeTag(tester, 11);
    await tippe(tester, find.text('UND'));
    await tippe(tester, find.byType(BildKnopf));

    expect(ergebnisse.single?.tage, {dez(10), dez(11)});
    expect(ergebnisse.single?.verknuepfung, Verknuepfung.und);
  });

  testWidgets('Haken ist gesperrt, solange nur der Anfang getippt ist', (
    tester,
  ) async {
    await oeffne(tester, start: DatumsAuswahl(tage: {dez(10)}));
    await tippe(tester, find.text('ODER'));
    await zeitspanneAn(tester);

    await tippeTag(tester, 14);
    expect(haken(tester), isNull);

    await tippeTag(tester, 16);
    expect(haken(tester), isNotNull);
  });

  testWidgets('Zeitspanne ausschalten verwirft den offenen Anfang', (
    tester,
  ) async {
    await oeffne(
      tester,
      start: DatumsAuswahl(tage: {dez(10)}, verknuepfung: Verknuepfung.oder),
    );
    await zeitspanneAn(tester);
    await tippeTag(tester, 14);

    // Derselbe Chip schaltet auch wieder aus.
    await zeitspanneAn(tester);

    expect(haken(tester), isNotNull);
  });

  testWidgets('offener Anfang aus der Auswahl wird beim Aufbau fortgesetzt', (
    tester,
  ) async {
    final meldungen = await zeigeKalender(
      tester,
      start: DatumsAuswahl(offenerAnfang: dez(14)),
    );
    expect(
      tester
          .widget<FilterChip>(find.widgetWithText(FilterChip, 'Zeitspanne'))
          .selected,
      isTrue,
    );

    await tippeTag(tester, 16);

    expect(meldungen.last.spannen, [spanne(14, 16)]);
    expect(meldungen.last.offenerAnfang, isNull);
  });

  testWidgets('ohne ersterTag ist auch Vergangenes wählbar', (tester) async {
    final meldungen = await zeigeKalender(tester);

    await tippeTag(tester, 7);

    expect(meldungen.last.tage, {dez(7)});
  });

  testWidgets('Tage vor ersterTag sind nicht wählbar, er selbst schon', (
    tester,
  ) async {
    final meldungen = await zeigeKalender(tester, ersterTag: dez(8));

    await tippeTag(tester, 7);
    expect(meldungen, isEmpty);

    await tippeTag(tester, 8);
    expect(meldungen.last.tage, {dez(8)});
  });

  testWidgets('ohne blaettern gibt es keine Monats-Pfeile', (tester) async {
    await zeigeKalender(tester, blaettern: false);

    expect(find.byIcon(Icons.chevron_left_rounded), findsNothing);
    expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
  });

  testWidgets('mit zeitspanne false gibt es keinen Zeitspanne-Chip', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        SingleChildScrollView(
          child: ScrubbitKalender(
            auswahl: const DatumsAuswahl(),
            heute: dez(8),
            zeitspanne: false,
            onGeaendert: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilterChip, 'Zeitspanne'), findsNothing);
  });

  testWidgets('ohne Zeitspanne kommt der Hinweis erst ab zwei Tagen', (
    tester,
  ) async {
    var auswahl = const DatumsAuswahl();
    await tester.pumpWidget(
      app(
        SingleChildScrollView(
          child: StatefulBuilder(
            builder: (context, setState) => ScrubbitKalender(
              auswahl: auswahl,
              heute: dez(8),
              zeitspanne: false,
              onGeaendert: (neu) => setState(() => auswahl = neu),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final hinweis = find.textContaining('Bitte UND oder ODER');

    await tippeTag(tester, 10);
    expect(hinweis, findsNothing);

    await tippeTag(tester, 11);
    expect(hinweis, findsOneWidget);
    expect(find.textContaining('Spanne'), findsNothing);
  });

  testWidgets('X gibt null zurück', (tester) async {
    final ergebnisse = await oeffne(
      tester,
      start: DatumsAuswahl(tage: {dez(10)}, verknuepfung: Verknuepfung.und),
    );

    await tippe(tester, find.byType(CloseButton));

    expect(ergebnisse, [null]);
  });

  testWidgets('schmal öffnet ein BottomSheet, breit einen Dialog rechts', (
    tester,
  ) async {
    await oeffne(tester);
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await oeffne(tester, groesse: const Size(1200, 1000));
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    expect(tester.getCenter(find.text('Datum wählen')).dx, greaterThan(600));
  });
}
