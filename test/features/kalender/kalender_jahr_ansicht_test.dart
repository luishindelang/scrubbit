import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/l10n/l10n.dart';
import 'package:scrubbit/features/kalender/presentation/kalender_jahr_ansicht.dart';

Future<void> _pump(
  WidgetTester tester, {
  Map<DateTime, JahresTag> tage = const {},
  ValueChanged<DateTime>? onMonat,
  double breite = 1200,
  DateTime? heute,
}) async {
  tester.view.physicalSize = Size(breite, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: KalenderJahrAnsicht(
            jahr: 2026,
            tage: tage,
            heute: heute ?? DateTime(2026, 7, 23),
            onMonat: onMonat,
          ),
        ),
      ),
    ),
  );
}

Color? _fuellung(WidgetTester tester, String key) {
  final box = tester.widget<Container>(find.byKey(ValueKey(key)));
  return (box.decoration as BoxDecoration?)?.color;
}

ColorScheme _scheme(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(KalenderJahrAnsicht))).colorScheme;

void main() {
  testWidgets('Handy 390: Name steht ganz, „X Aufgaben“ darunter', (
    tester,
  ) async {
    await _pump(tester, breite: 390);
    final name = find.text('September');
    expect(tester.widget<Text>(name).maxLines, 1);
    expect(
      tester.getSize(name).height,
      tester.getSize(find.text('Mai')).height,
    );
    expect(
      tester.getTopLeft(find.text('0 Aufgaben').first).dy,
      greaterThan(tester.getBottomLeft(find.text('Januar')).dy - 1),
    );
  });

  testWidgets('zeigt alle zwölf Monate', (tester) async {
    await _pump(tester);
    for (final m in [
      'Januar',
      'Februar',
      'März',
      'April',
      'Mai',
      'Juni',
      'Juli',
      'August',
      'September',
      'Oktober',
      'November',
      'Dezember',
    ]) {
      expect(find.text(m), findsOneWidget, reason: m);
    }
  });

  testWidgets('Monatszahl ist die Summe der Tage, Einzahl bei 1', (
    tester,
  ) async {
    await _pump(
      tester,
      tage: {
        DateTime(2026, 3, 5): (anzahl: 2, wichtig: false, farben: const []),
        DateTime(2026, 3, 9): (anzahl: 3, wichtig: true, farben: const []),
        DateTime(2026, 5, 1): (anzahl: 1, wichtig: false, farben: const []),
      },
    );
    expect(find.text('5 Aufgaben'), findsOneWidget);
    expect(find.text('1 Aufgabe'), findsOneWidget);
    expect(find.text('0 Aufgaben'), findsNWidgets(10));
  });

  testWidgets('nur Tage mit wichtiger Aufgabe sind neongelb', (tester) async {
    await _pump(
      tester,
      tage: {
        DateTime(2026, 3, 5): (anzahl: 1, wichtig: true, farben: const []),
        DateTime(2026, 3, 6): (anzahl: 1, wichtig: false, farben: const []),
      },
    );
    final gelb = _scheme(tester).tertiaryContainer;
    expect(_fuellung(tester, 'tag-2026-3-5'), gelb);
    expect(_fuellung(tester, 'tag-2026-3-6'), isNot(gelb));
    expect(_fuellung(tester, 'tag-2026-3-7'), isNot(gelb));
  });

  testWidgets('Punkte: höchstens drei, geliefert Farbe, sonst outline', (
    tester,
  ) async {
    await _pump(
      tester,
      tage: {
        DateTime(2026, 3, 5): (
          anzahl: 5,
          wichtig: false,
          farben: const [Colors.red, Colors.green, Colors.blue, Colors.pink],
        ),
        DateTime(2026, 3, 6): (anzahl: 1, wichtig: false, farben: const []),
      },
    );
    expect(find.byKey(const ValueKey('punkt-2026-3-5-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('punkt-2026-3-5-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('punkt-2026-3-5-3')), findsNothing);
    expect(_fuellung(tester, 'punkt-2026-3-5-1'), Colors.green);
    expect(find.byKey(const ValueKey('punkt-2026-3-7-0')), findsNothing);
    expect(_fuellung(tester, 'punkt-2026-3-6-0'), _scheme(tester).outline);
  });

  testWidgets('Monat antippen meldet den 1. des Monats', (tester) async {
    DateTime? gemeldet;
    await _pump(tester, onMonat: (m) => gemeldet = m);
    await tester.tap(find.text('Mai'));
    expect(gemeldet, DateTime(2026, 5));
  });

  testWidgets('Breite wählt 4 Spalten am Tablet, 2 am Handy', (tester) async {
    // 4 Spalten: Januar bis April stehen in einer Zeile, Mai darunter.
    await _pump(tester);
    final ersteZeile = tester.getTopLeft(find.text('April')).dy;
    expect(tester.getTopLeft(find.text('Januar')).dy, ersteZeile);
    expect(tester.getTopLeft(find.text('Mai')).dy, greaterThan(ersteZeile));

    await _pump(tester, breite: 390);
    final handyZeile = tester.getTopLeft(find.text('Januar')).dy;
    expect(tester.getTopLeft(find.text('Februar')).dy, handyZeile);
    expect(tester.getTopLeft(find.text('März')).dy, greaterThan(handyZeile));
  });

  testWidgets('Tage stehen im richtigen Wochentag, Monatslänge stimmt', (
    tester,
  ) async {
    await _pump(tester);
    // 1. Februar 2026 ist ein Sonntag: ganz rechts; 1. Januar (Do) davor.
    final feb1 = tester.getTopLeft(find.byKey(const ValueKey('tag-2026-2-1')));
    final feb2 = tester.getTopLeft(find.byKey(const ValueKey('tag-2026-2-2')));
    expect(feb2.dx, lessThan(feb1.dx));
    expect(feb2.dy, greaterThan(feb1.dy));
    expect(find.byKey(const ValueKey('tag-2026-2-28')), findsOneWidget);
    expect(find.byKey(const ValueKey('tag-2026-2-29')), findsNothing);
  });

  testWidgets('heute trägt die Heute-Markierung', (tester) async {
    await _pump(tester, heute: DateTime(2026, 7, 23));
    final s = _scheme(tester);
    expect(_fuellung(tester, 'tag-2026-7-23'), s.secondaryContainer);
    expect(_fuellung(tester, 'tag-2026-7-22'), isNot(s.secondaryContainer));
  });
}
