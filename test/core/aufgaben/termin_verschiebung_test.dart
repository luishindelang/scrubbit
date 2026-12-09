import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/termin.dart';
import 'package:scrubbit/core/aufgaben/verschiebung.dart';

void main() {
  // Mittwoch 23.07.2025; Woche bis So 27.07.; Monatsende Do 31.07.
  final heute = DateTime(2025, 7, 23);
  DateTime juli(int tag) => DateTime(2025, 7, tag);
  DateTimeRange tag(int t) => DateTimeRange(start: juli(t), end: juli(t));
  DateTimeRange spanne(int a, int b) =>
      DateTimeRange(start: juli(a), end: juli(b));

  Verschiebung v(int von, int auf, {String id = 't1'}) => Verschiebung(
    householdId: 'a',
    aufgabeId: id,
    von: juli(von),
    auf: juli(auf),
  );

  Aufgabe einmalig(List<DateTimeRange> tage, {Wann? wann}) => Aufgabe(
    id: 't1',
    householdId: 'a',
    emoji: '🧹',
    titel: 'T',
    art: Art.einmalig,
    wann: wann,
    tage: tage,
  );

  Aufgabe wiederkehrend(List<int> wochentage) => Aufgabe(
    id: 't1',
    householdId: 'a',
    emoji: '🧹',
    titel: 'T',
    art: Art.wiederkehrend,
    rhythmusAnzahl: 1,
    rhythmusEinheit: RhythmusEinheit.wochen,
    wochentage: wochentage,
    beginnt: juli(1),
  );

  group('wiederkehrend', () {
    test('Vorkommen von heute auf Freitag wechselt in Woche', () {
      final t = terminFuer(
        wiederkehrend(const [3]),
        heute,
        verschiebungen: [v(23, 25)],
      )!;

      expect(t.spalte, Spalte.woche);
      expect(t.tage, [tag(25)]);
    });

    test('verschobenes Vorkommen merkt sich den Ursprungstag in von', () {
      final t = terminFuer(
        wiederkehrend(const [3]),
        heute,
        verschiebungen: [v(23, 25)],
      )!;

      expect(t.von, juli(23));
    });

    test('Vorkommen von heute auf den 29. wechselt in Monat', () {
      final t = terminFuer(
        wiederkehrend(const [3]),
        heute,
        verschiebungen: [v(23, 29)],
      )!;

      // Nächstes Vorkommen ist Mi 30.07., der verschobene Tag liegt davor.
      expect(t.spalte, Spalte.monat);
      expect(t.tage.first, tag(29));
      expect(t.von, juli(23));
    });

    test('verpasstes Vorkommen in der Vergangenheit erscheint heute', () {
      // Freitag 18.07. war vor heute; verschoben auf heute.
      final t = terminFuer(
        wiederkehrend(const [5]),
        heute,
        verschiebungen: [v(18, 23)],
      )!;

      expect(t.spalte, Spalte.heute);
      expect(t.tage, [tag(23)]);
      expect(t.von, juli(18));
    });

    test('verpasstes Vorkommen in der Vergangenheit erscheint morgen', () {
      final t = terminFuer(
        wiederkehrend(const [5]),
        heute,
        verschiebungen: [v(18, 24)],
      )!;

      expect(t.spalte, Spalte.woche);
      expect(t.tage.first, tag(24));
      expect(t.von, juli(18));
    });

    test('Ziel in der Vergangenheit wird ignoriert', () {
      final t = terminFuer(
        wiederkehrend(const [3]),
        heute,
        verschiebungen: [v(23, 22)],
      )!;

      expect(t.spalte, Spalte.heute);
      expect(t.tage, [tag(23)]);
    });

    test('Verschiebung einer anderen Aufgabe ändert nichts', () {
      final t = terminFuer(
        wiederkehrend(const [3]),
        heute,
        verschiebungen: [v(23, 25, id: 'andere')],
      )!;

      expect(t.spalte, Spalte.heute);
      expect(t.tage, [tag(23)]);
    });
  });

  group('einmalig', () {
    test('Einzeltag wird zum Einzeltag auf, von ist der Starttag', () {
      final t = terminFuer(
        einmalig([tag(25)]),
        heute,
        verschiebungen: [v(25, 29)],
      )!;

      expect(t.spalte, Spalte.monat);
      expect(t.tage, [tag(29)]);
      expect(t.von, juli(25));
    });

    test('Spanne wird zum Einzeltag auf, von ist ihr Starttag', () {
      final t = terminFuer(
        einmalig([spanne(24, 30)]),
        heute,
        verschiebungen: [v(24, 25)],
      )!;

      expect(t.spalte, Spalte.woche);
      expect(t.tage, [tag(25)]);
      expect(t.von, juli(24));
    });

    test('ganze Woche ohne Tage hat von = Starttag der Spanne', () {
      final t = terminFuer(
        einmalig([spanne(21, 27)], wann: Wann.woche),
        heute,
      )!;

      expect(t.von, juli(21));
    });

    test('ganze Woche wird mit Verschiebung zum Einzeltag auf', () {
      final t = terminFuer(
        einmalig([spanne(21, 27)], wann: Wann.woche),
        heute,
        verschiebungen: [v(21, 24)],
      )!;

      expect(t.spalte, Spalte.woche);
      expect(t.tage, [tag(24)]);
      expect(t.von, juli(21));
    });

    test('ganzer Monat wird mit Verschiebung zum Einzeltag auf', () {
      final t = terminFuer(
        einmalig([spanne(1, 31)], wann: Wann.monat),
        heute,
        verschiebungen: [v(1, 30)],
      )!;

      expect(t.spalte, Spalte.monat);
      expect(t.tage, [tag(30)]);
      expect(t.von, juli(1));
    });

    test('Verschiebung einer anderen Aufgabe ändert nichts', () {
      final t = terminFuer(
        einmalig([tag(25)]),
        heute,
        verschiebungen: [v(25, 29, id: 'andere')],
      )!;

      expect(t.spalte, Spalte.woche);
      expect(t.tage, [tag(25)]);
    });
  });
}
