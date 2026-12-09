import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/verpasst.dart';
import 'package:scrubbit/core/aufgaben/verschiebung.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/core/erledigungen/erledigung.dart';

void main() {
  // Mittwoch 23.07.2025, gestern Di 22.07.
  final heute = DateTime(2025, 7, 23, 10);
  DateTime juli(int tag) => DateTime(2025, 7, tag);
  DateTimeRange tag(int t) => DateTimeRange(start: juli(t), end: juli(t));
  DateTimeRange spanne(int a, int b) =>
      DateTimeRange(start: juli(a), end: juli(b));

  Aufgabe einmalig(
    List<DateTimeRange> tage, {
    String id = 't1',
    bool wichtig = false,
    bool geloescht = false,
    Verknuepfung? verknuepfung,
  }) => Aufgabe(
    id: id == 'ohne' ? null : id,
    householdId: 'a',
    emoji: '🧹',
    titel: 'T$id',
    art: Art.einmalig,
    wichtig: wichtig,
    geloescht: geloescht,
    verknuepfung: verknuepfung,
    tage: tage,
  );

  Aufgabe taeglich({DateTime? beginnt, DateTime? angelegt}) => Aufgabe(
    id: 't1',
    householdId: 'a',
    emoji: '🧹',
    titel: 'T',
    art: Art.wiederkehrend,
    rhythmusAnzahl: 1,
    rhythmusEinheit: RhythmusEinheit.tage,
    beginnt: beginnt,
    angelegt: angelegt,
  );

  Erledigung erledigt(DateTimeRange? geplant) => Erledigung(
    householdId: 'a',
    aufgabeId: 't1',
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

  test('verpasstTageZurueck ist 7', () {
    expect(verpasstTageZurueck, 7);
  });

  group('einmalig', () {
    test('Tag gestern, nicht erledigt, ist verpasst', () {
      final l = verpasstFuer([
        einmalig([tag(22)]),
      ], heute);

      expect(l, hasLength(1));
      expect(l.single.aufgabe.id, 't1');
    });

    test('Tag heute ist nicht verpasst', () {
      expect(
        verpasstFuer([
          einmalig([tag(23)]),
        ], heute),
        isEmpty,
      );
    });

    test('Tag gestern mit Erledigung ist nicht verpasst', () {
      final l = verpasstFuer(
        [
          einmalig([tag(22)]),
        ],
        heute,
        erledigungen: [erledigt(null)],
      );

      expect(l, isEmpty);
    });

    test('Verschiebung auf morgen ist nicht verpasst', () {
      final l = verpasstFuer(
        [
          einmalig([tag(20)]),
        ],
        heute,
        verschiebungen: [v(20, 24)],
      );

      expect(l, isEmpty);
    });

    test(
      'Verschiebung auf gestern ist verpasst mit Zieltag, von = Ursprung',
      () {
        final l = verpasstFuer(
          [
            einmalig([tag(20)]),
          ],
          heute,
          verschiebungen: [v(20, 22)],
        );

        expect(l.single.termin.tage, [tag(22)]);
        expect(l.single.termin.von, juli(20));
      },
    );

    test('Spanne Mo–So ist am Montag danach ein Eintrag', () {
      final l = verpasstFuer([
        einmalig([spanne(21, 27)]),
      ], DateTime(2025, 7, 28, 9));

      expect(l, hasLength(1));
      expect(l.single.termin.tage, [spanne(21, 27)]);
    });

    test('Spanne Mo–So ist am Sonntag noch nicht verpasst', () {
      final l = verpasstFuer([
        einmalig([spanne(21, 27)]),
      ], DateTime(2025, 7, 27, 9));

      expect(l, isEmpty);
    });

    test(
      'UND mit zwei vergangenen Tagen, einer erledigt, gibt einen Eintrag',
      () {
        final l = verpasstFuer(
          [
            einmalig([tag(20), tag(21)], verknuepfung: Verknuepfung.und),
          ],
          heute,
          erledigungen: [erledigt(tag(20))],
        );

        expect(l, hasLength(1));
        expect(l.single.termin.tage, [tag(21)]);
      },
    );

    test('UND mit zwei vergangenen Tagen gibt je Tag einen Eintrag', () {
      final l = verpasstFuer([
        einmalig([tag(20), tag(21)], verknuepfung: Verknuepfung.und),
      ], heute);

      expect(l, hasLength(2));
    });
  });

  group('einmalig ODER mit mehreren Einträgen', () {
    const oder = Verknuepfung.oder;

    test('Di+Do, heute Mi: noch nicht verpasst', () {
      final l = verpasstFuer([
        einmalig([tag(22), tag(24)], verknuepfung: oder),
      ], heute);

      expect(l, isEmpty);
    });

    test('Di+Do, heute Fr, nichts erledigt: genau ein Eintrag', () {
      final l = verpasstFuer([
        einmalig([tag(22), tag(24)], verknuepfung: oder),
      ], DateTime(2025, 7, 25, 9));

      expect(l, hasLength(1));
      expect(l.single.termin.tage, [tag(22), tag(24)]);
      expect(l.single.termin.von, juli(22));
    });

    test('Di erledigt (geplant Di–Do), heute Fr: nicht verpasst', () {
      final l = verpasstFuer(
        [
          einmalig([tag(22), tag(24)], verknuepfung: oder),
        ],
        DateTime(2025, 7, 25, 9),
        erledigungen: [erledigt(spanne(22, 24))],
      );

      expect(l, isEmpty);
    });

    test('UND Di+Do, heute Fr, nur Di erledigt: nur Do', () {
      final l = verpasstFuer(
        [
          einmalig([tag(22), tag(24)], verknuepfung: Verknuepfung.und),
        ],
        DateTime(2025, 7, 25, 9),
        erledigungen: [erledigt(tag(22))],
      );

      expect(l, hasLength(1));
      expect(l.single.termin.tage, [tag(24)]);
    });
  });

  group('wiederkehrend', () {
    test('täglich gibt je Tag einen Eintrag, nie älter als 7 Tage', () {
      final l = verpasstFuer([taeglich(beginnt: juli(1))], heute);

      expect(l.map((e) => e.termin.von), [
        for (var t = 16; t <= 22; t++) juli(t),
      ]);
    });

    test('Beginn heute gibt nichts', () {
      expect(verpasstFuer([taeglich(beginnt: juli(23))], heute), isEmpty);
    });

    test('erst ab Anlegen: angelegt vorgestern gibt zwei Einträge', () {
      final l = verpasstFuer([taeglich(angelegt: juli(21))], heute);

      expect(l.map((e) => e.termin.von), [juli(21), juli(22)]);
    });

    test('ein erledigtes Vorkommen fehlt', () {
      final l = verpasstFuer(
        [taeglich(beginnt: juli(1))],
        heute,
        erledigungen: [erledigt(tag(20))],
      );

      expect(l.map((e) => e.termin.von), isNot(contains(juli(20))));
      expect(l, hasLength(6));
    });
  });

  group('Ausschluss', () {
    test('gelöschte Aufgabe wird ignoriert', () {
      expect(
        verpasstFuer([
          einmalig([tag(22)], geloescht: true),
        ], heute),
        isEmpty,
      );
    });

    test('Aufgabe ohne id wird ignoriert', () {
      expect(
        verpasstFuer([
          einmalig([tag(22)], id: 'ohne'),
        ], heute),
        isEmpty,
      );
    });
  });

  test('Termin trägt von, tage, verpasst und verknuepfung', () {
    final t = verpasstFuer([
      einmalig([tag(21)], verknuepfung: Verknuepfung.und),
    ], heute).single.termin;

    expect(t.von, juli(21));
    expect(t.tage, [tag(21)]);
    expect(t.verpasst, isTrue);
    expect(t.verknuepfung, Verknuepfung.und);
  });

  test('wichtige stehen zuerst, dann der älteste Tag', () {
    final l = verpasstFuer([
      einmalig([tag(22)], id: 'a', wichtig: true),
      einmalig([tag(20)], id: 'b'),
      einmalig([tag(21)], id: 'c', wichtig: true),
    ], heute);

    expect(l.map((e) => e.aufgabe.id), ['c', 'a', 'b']);
  });

  group('alleWichtig', () {
    test('false lässt das wichtig-Flag der Aufgabe unverändert', () {
      final l = verpasstFuer([
        einmalig([tag(22)]),
      ], heute);

      expect(l.single.aufgabe.wichtig, isFalse);
    });

    test('true macht jedes Ergebnis wichtig', () {
      final l = verpasstFuer(
        [
          einmalig([tag(22)], id: 'a'),
          einmalig([tag(21)], id: 'b', wichtig: true),
        ],
        heute,
        alleWichtig: true,
      );

      expect(l.map((e) => e.aufgabe.wichtig), [true, true]);
    });

    test('true sortiert alle nach ältestem Tag statt wichtige zuerst', () {
      final l = verpasstFuer(
        [
          einmalig([tag(22)], id: 'a', wichtig: true),
          einmalig([tag(20)], id: 'b'),
          einmalig([tag(21)], id: 'c'),
        ],
        heute,
        alleWichtig: true,
      );

      expect(l.map((e) => e.aufgabe.id), ['b', 'c', 'a']);
    });
  });
}
