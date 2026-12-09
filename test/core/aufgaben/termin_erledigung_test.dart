import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/termin.dart';
import 'package:scrubbit/core/aufgaben/verschiebung.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/core/erledigungen/erledigung.dart';

void main() {
  // Mittwoch 23.07.2025; Woche bis So 27.07.; Monatsende Do 31.07.
  final heute = DateTime(2025, 7, 23);
  DateTime juli(int tag) => DateTime(2025, 7, tag);
  DateTimeRange tag(int t) => DateTimeRange(start: juli(t), end: juli(t));
  DateTimeRange spanne(int a, int b) =>
      DateTimeRange(start: juli(a), end: juli(b));

  Erledigung erledigt({String id = 't1', DateTimeRange? geplant}) => Erledigung(
    householdId: 'a',
    aufgabeId: id,
    wer: const ['u1'],
    erledigtAm: DateTime.utc(2025, 7, 23, 8),
    punkte: 1,
    geplant: geplant,
  );

  Verschiebung v(int von, int auf) => Verschiebung(
    householdId: 'a',
    aufgabeId: 't1',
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

  final mittwochs = Aufgabe(
    id: 't1',
    householdId: 'a',
    emoji: '🧹',
    titel: 'T',
    art: Art.wiederkehrend,
    rhythmusAnzahl: 1,
    rhythmusEinheit: RhythmusEinheit.wochen,
    wochentage: const [3],
    beginnt: juli(1),
  );

  group('einmalig', () {
    test('erledigter Tag ohne geplant gibt null', () {
      final t = terminFuer(
        einmalig([tag(23)]),
        heute,
        erledigungen: [erledigt()],
      );

      expect(t, isNull);
    });

    test('Erledigung mit geplant gleich dem Tag gibt null', () {
      final t = terminFuer(
        einmalig([tag(23)]),
        heute,
        erledigungen: [erledigt(geplant: tag(23))],
      );

      expect(t, isNull);
    });

    test('Erledigung einer anderen aufgabeId lässt den Termin stehen', () {
      final t = terminFuer(
        einmalig([tag(23)]),
        heute,
        erledigungen: [erledigt(id: 'andere')],
      )!;

      expect(t.spalte, Spalte.heute);
      expect(t.tage, [tag(23)]);
    });

    test('ganze Woche erledigt gibt null', () {
      final t = terminFuer(
        einmalig([spanne(21, 27)], wann: Wann.woche),
        heute,
        erledigungen: [erledigt()],
      );

      expect(t, isNull);
    });

    test('ganzer Monat erledigt gibt null', () {
      final t = terminFuer(
        einmalig([spanne(1, 31)], wann: Wann.monat),
        heute,
        erledigungen: [erledigt()],
      );

      expect(t, isNull);
    });

    test('zwei Tage, einer erledigt: nur der andere bleibt in tage', () {
      final t = terminFuer(
        einmalig([tag(23), tag(25)]),
        heute,
        erledigungen: [erledigt(geplant: tag(23))],
      )!;

      expect(t.tage, [tag(25)]);
    });

    test('verschoben und auf dem neuen Tag erledigt gibt null', () {
      final t = terminFuer(
        einmalig([tag(25)]),
        heute,
        verschiebungen: [v(25, 29)],
        erledigungen: [erledigt(geplant: tag(29))],
      );

      expect(t, isNull);
    });
  });

  group('wiederkehrend', () {
    test('erledigtes heutiges Vorkommen zeigt das nächste', () {
      final t = terminFuer(
        mittwochs,
        heute,
        erledigungen: [erledigt(geplant: tag(23))],
      )!;

      expect(t.spalte, Spalte.monat);
      expect(t.tage, [tag(30)]);
    });

    test('Erledigung von gestern lässt das heutige Vorkommen stehen', () {
      final t = terminFuer(
        mittwochs,
        heute,
        erledigungen: [erledigt(geplant: tag(22))],
      )!;

      expect(t.spalte, Spalte.heute);
      expect(t.tage, [tag(23)]);
    });

    test('verschoben und am Zieltag erledigt lässt das Vorkommen weg', () {
      final t = terminFuer(
        mittwochs,
        heute,
        verschiebungen: [v(23, 25)],
        erledigungen: [erledigt(geplant: tag(25))],
      )!;

      expect(t.tage, [tag(30)]);
      expect(t.tage, isNot(contains(tag(25))));
    });
  });

  group('UND/ODER mit mehreren Tagen', () {
    Aufgabe mehrere(Verknuepfung v) => Aufgabe(
      id: 't1',
      householdId: 'a',
      emoji: '🧹',
      titel: 'T',
      art: Art.einmalig,
      wann: Wann.woche,
      verknuepfung: v,
      tage: [tag(23), tag(25)],
    );

    test('UND: ein abgehakter Tag lässt den anderen stehen', () {
      final t = terminFuer(
        mehrere(Verknuepfung.und),
        heute,
        erledigungen: [erledigt(geplant: tag(23))],
      );
      expect(t!.tage, [tag(25)]);
    });

    test('UND: alle Tage abgehakt, nichts mehr offen', () {
      final t = terminFuer(
        mehrere(Verknuepfung.und),
        heute,
        erledigungen: [
          erledigt(geplant: tag(23)),
          erledigt(geplant: tag(25)),
        ],
      );
      expect(t, isNull);
    });

    test('ODER: eine Spanne über beide Tage erledigt alles', () {
      final t = terminFuer(
        mehrere(Verknuepfung.oder),
        heute,
        erledigungen: [erledigt(geplant: spanne(23, 25))],
      );
      expect(t, isNull);
    });
  });
}
