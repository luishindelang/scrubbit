import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/termin.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';

void main() {
  // Mittwoch 23.07.2025; Woche Mo 21.07. bis So 27.07.; Monatsende Do 31.07.
  final heute = DateTime(2025, 7, 23);
  DateTime juli(int tag) => DateTime(2025, 7, tag);
  DateTimeRange tag(DateTime d) => DateTimeRange(start: d, end: d);
  DateTimeRange spanne(DateTime a, DateTime b) =>
      DateTimeRange(start: a, end: b);

  Aufgabe einmalig(
    List<DateTimeRange> tage, {
    Wann? wann,
    Verknuepfung? verknuepfung,
  }) => Aufgabe(
    householdId: 'a',
    emoji: '🧹',
    titel: 'T',
    art: Art.einmalig,
    wann: wann,
    tage: tage,
    verknuepfung: verknuepfung,
  );

  Aufgabe wiederkehrend(
    RhythmusEinheit einheit, {
    int anzahl = 1,
    List<int> wochentage = const [],
    List<DateTime> kalendertage = const [],
    DateTime? beginnt,
    DateTime? angelegt,
    Endet endet = Endet.nie,
    int? endetAnzahl,
    DateTime? endetAm,
    bool abAbhaken = false,
    Verknuepfung? verknuepfung,
  }) => Aufgabe(
    householdId: 'a',
    emoji: '🧹',
    titel: 'T',
    art: Art.wiederkehrend,
    rhythmusAnzahl: anzahl,
    rhythmusEinheit: einheit,
    wochentage: wochentage,
    kalendertage: kalendertage,
    beginnt: beginnt,
    angelegt: angelegt,
    endet: endet,
    endetAnzahl: endetAnzahl,
    endetAm: endetAm,
    abAbhaken: abAbhaken,
    verknuepfung: verknuepfung,
  );

  List<DateTime> vk(Aufgabe a, DateTime von, DateTime bis) =>
      vorkommen(a, von: von, bis: bis);

  group('terminFuer einmalig', () {
    test('heute steht in Heute', () {
      final t = terminFuer(einmalig([tag(heute)]), heute)!;

      expect(t.spalte, Spalte.heute);
      expect(t.tage, [tag(heute)]);
    });

    test('Uhrzeit von heute wird ignoriert', () {
      final t = terminFuer(
        einmalig([tag(heute)]),
        DateTime(2025, 7, 23, 15, 30),
      )!;

      expect(t.spalte, Spalte.heute);
    });

    test('morgen steht in Woche', () {
      expect(
        terminFuer(einmalig([tag(juli(24))]), heute)!.spalte,
        Spalte.woche,
      );
    });

    test('Sonntag steht noch in Woche', () {
      expect(
        terminFuer(einmalig([tag(juli(27))]), heute)!.spalte,
        Spalte.woche,
      );
    });

    test('Montag nach der Woche steht in Monat', () {
      expect(
        terminFuer(einmalig([tag(juli(28))]), heute)!.spalte,
        Spalte.monat,
      );
    });

    test('Monatsende steht in Monat', () {
      expect(
        terminFuer(einmalig([tag(juli(31))]), heute)!.spalte,
        Spalte.monat,
      );
    });

    test('erster Tag des nächsten Monats ist nichts Anstehendes', () {
      expect(terminFuer(einmalig([tag(DateTime(2025, 8, 1))]), heute), isNull);
    });

    test('gestern ist vergangen und gibt null', () {
      expect(terminFuer(einmalig([tag(juli(22))]), heute), isNull);
    });

    test('Spanne über heute steht in Heute mit Originalspanne', () {
      final t = terminFuer(einmalig([spanne(juli(23), juli(25))]), heute)!;

      expect(t.spalte, Spalte.heute);
      expect(t.tage, [spanne(juli(23), juli(25))]);
    });

    test('Spanne die vor heute begann und heute endet steht in Heute', () {
      final t = terminFuer(einmalig([spanne(juli(21), juli(23))]), heute)!;

      expect(t.spalte, Spalte.heute);
      expect(t.tage, [spanne(juli(21), juli(23))]);
    });

    test('Spanne die gestern endete gibt null', () {
      expect(terminFuer(einmalig([spanne(juli(20), juli(22))]), heute), isNull);
    });

    test('Spanne ab morgen: Kandidat ist ihr Start, Spalte Woche', () {
      final t = terminFuer(einmalig([spanne(juli(24), juli(30))]), heute)!;

      expect(t.spalte, Spalte.woche);
      expect(t.tage, [spanne(juli(24), juli(30))]);
    });

    test('zwei Einzeltage Samstag und Sonntag stehen in Woche mit beiden', () {
      final t = terminFuer(
        einmalig([
          tag(juli(27)),
          tag(juli(26)),
        ], verknuepfung: Verknuepfung.oder),
        heute,
      )!;

      expect(t.spalte, Spalte.woche);
      expect(t.tage, [tag(juli(26)), tag(juli(27))]);
      expect(t.verknuepfung, Verknuepfung.oder);
    });

    test('Termin übernimmt die Verknüpfung der Aufgabe', () {
      final t = terminFuer(
        einmalig([
          tag(juli(26)),
          tag(juli(27)),
        ], verknuepfung: Verknuepfung.und),
        heute,
      )!;

      expect(t.verknuepfung, Verknuepfung.und);
    });

    test('mehrere Tage: nur die in der frühesten Spalte kommen in tage', () {
      final t = terminFuer(einmalig([tag(juli(29)), tag(juli(26))]), heute)!;

      expect(t.spalte, Spalte.woche);
      expect(t.tage, [tag(juli(26))]);
    });

    test('vergangene Spannen werden ignoriert, die künftige bestimmt', () {
      final t = terminFuer(einmalig([tag(juli(10)), tag(juli(29))]), heute)!;

      expect(t.spalte, Spalte.monat);
      expect(t.tage, [tag(juli(29))]);
    });

    test('heute und Woche zugleich: Heute gewinnt, nur heutige Spanne', () {
      final t = terminFuer(einmalig([tag(juli(25)), tag(heute)]), heute)!;

      expect(t.spalte, Spalte.heute);
      expect(t.tage, [tag(heute)]);
    });

    test('ohne Spannen gibt null', () {
      expect(terminFuer(einmalig(const []), heute), isNull);
    });
  });

  group('terminFuer Fenster', () {
    test('heute = Sonntag: Woche ist leer, Montag steht in Monat', () {
      final sonntag = juli(27);

      expect(
        terminFuer(einmalig([tag(juli(28))]), sonntag)!.spalte,
        Spalte.monat,
      );
      expect(
        terminFuer(einmalig([tag(sonntag)]), sonntag)!.spalte,
        Spalte.heute,
      );
    });

    test('heute = Sonntag: wiederkehrend am Montag steht in Monat', () {
      final a = wiederkehrend(
        RhythmusEinheit.wochen,
        wochentage: const [1],
        beginnt: juli(1),
      );

      final t = terminFuer(a, juli(27))!;

      expect(t.spalte, Spalte.monat);
      expect(t.tage, [tag(juli(28))]);
    });

    test('Sonntag nach Monatsende: Tag danach steht in Woche', () {
      // Mi 30.07.: Woche reicht bis So 03.08., Monat ist leer.
      final mi = juli(30);

      expect(
        terminFuer(einmalig([tag(DateTime(2025, 8, 1))]), mi)!.spalte,
        Spalte.woche,
      );
      expect(
        terminFuer(einmalig([tag(DateTime(2025, 8, 3))]), mi)!.spalte,
        Spalte.woche,
      );
    });

    test('Sonntag nach Monatsende: Montag danach gibt null', () {
      expect(
        terminFuer(einmalig([tag(DateTime(2025, 8, 4))]), juli(30)),
        isNull,
      );
    });

    test(
      'Woche über die Monatsgrenze: wiederkehrend am Sonntag im Folgemonat',
      () {
        final a = wiederkehrend(
          RhythmusEinheit.wochen,
          wochentage: const [7],
          beginnt: juli(1),
        );

        final t = terminFuer(a, juli(30))!;

        expect(t.spalte, Spalte.woche);
        expect(t.tage, [tag(DateTime(2025, 8, 3))]);
      },
    );
  });

  group('terminFuer ganze Woche und ganzer Monat', () {
    test('ganze Woche steht in Woche ohne Tage', () {
      final t = terminFuer(
        einmalig([spanne(juli(21), juli(27))], wann: Wann.woche),
        heute,
      )!;

      expect(t.spalte, Spalte.woche);
      expect(t.tage, isEmpty);
    });

    test('ganze Woche die vor heute endete gibt null', () {
      expect(
        terminFuer(
          einmalig([spanne(juli(14), juli(20))], wann: Wann.woche),
          heute,
        ),
        isNull,
      );
    });

    test('ganze Woche nächste Woche steht in Woche ohne Tage', () {
      final t = terminFuer(
        einmalig([spanne(juli(28), DateTime(2025, 8, 3))], wann: Wann.woche),
        heute,
      )!;

      expect(t.spalte, Spalte.woche);
      expect(t.tage, isEmpty);
    });

    test('ganzer Monat steht in Monat ohne Tage', () {
      final t = terminFuer(
        einmalig([spanne(juli(1), juli(31))], wann: Wann.monat),
        heute,
      )!;

      expect(t.spalte, Spalte.monat);
      expect(t.tage, isEmpty);
    });

    test('wann woche mit einem Tag ist ein Einzeltag, keine ganze Woche', () {
      final t = terminFuer(einmalig([tag(juli(25))], wann: Wann.woche), heute)!;

      expect(t.spalte, Spalte.woche);
      expect(t.tage, [tag(juli(25))]);
    });

    test('wann monat mit einem Tag ist ein Einzeltag, kein ganzer Monat', () {
      final t = terminFuer(einmalig([tag(juli(29))], wann: Wann.monat), heute)!;

      expect(t.spalte, Spalte.monat);
      expect(t.tage, [tag(juli(29))]);
    });

    test('wann monat mit Spanne mitten im Monat ist keine ganze Woche', () {
      final t = terminFuer(
        einmalig([spanne(juli(28), juli(30))], wann: Wann.monat),
        heute,
      )!;

      expect(t.tage, [spanne(juli(28), juli(30))]);
    });

    test('ganzer vergangener Monat gibt null', () {
      expect(
        terminFuer(
          einmalig([
            spanne(DateTime(2025, 6, 1), DateTime(2025, 6, 30)),
          ], wann: Wann.monat),
          heute,
        ),
        isNull,
      );
    });
  });

  group('terminFuer wiederkehrend', () {
    test('Tage alle 3 ab gestern: erstes Vorkommen am Freitag, Woche', () {
      final t = terminFuer(
        wiederkehrend(RhythmusEinheit.tage, anzahl: 3, beginnt: juli(22)),
        heute,
      )!;

      expect(t.spalte, Spalte.woche);
      expect(t.tage, [tag(juli(25))]);
    });

    test('Tage alle 3 mit Vorkommen heute steht in Heute', () {
      final t = terminFuer(
        wiederkehrend(RhythmusEinheit.tage, anzahl: 3, beginnt: juli(20)),
        heute,
      )!;

      expect(t.spalte, Spalte.heute);
      expect(t.tage, [tag(heute)]);
    });

    test('täglich ab Beginn in der Vergangenheit steht in Heute', () {
      final t = terminFuer(
        wiederkehrend(RhythmusEinheit.tage, beginnt: DateTime(2025, 1, 1)),
        heute,
      )!;

      expect(t.spalte, Spalte.heute);
    });

    test('Woche: alle Vorkommen der Spalte stehen in tage', () {
      final t = terminFuer(
        wiederkehrend(RhythmusEinheit.tage, beginnt: juli(25)),
        heute,
      )!;

      expect(t.spalte, Spalte.woche);
      expect(t.tage, [tag(juli(25)), tag(juli(26)), tag(juli(27))]);
    });

    test('Monat: Vorkommen bis Monatsende stehen in tage', () {
      final t = terminFuer(
        wiederkehrend(RhythmusEinheit.tage, beginnt: juli(29)),
        heute,
      )!;

      expect(t.spalte, Spalte.monat);
      expect(t.tage, [tag(juli(29)), tag(juli(30)), tag(juli(31))]);
    });

    test('Wochen mit Mittwoch steht in Heute', () {
      final t = terminFuer(
        wiederkehrend(
          RhythmusEinheit.wochen,
          wochentage: const [3],
          beginnt: juli(1),
        ),
        heute,
      )!;

      expect(t.spalte, Spalte.heute);
    });

    test('Wochen mit Samstag und Sonntag: beide in Woche', () {
      final t = terminFuer(
        wiederkehrend(
          RhythmusEinheit.wochen,
          wochentage: const [6, 7],
          beginnt: juli(1),
          verknuepfung: Verknuepfung.oder,
        ),
        heute,
      )!;

      expect(t.spalte, Spalte.woche);
      expect(t.tage, [tag(juli(26)), tag(juli(27))]);
      expect(t.verknuepfung, Verknuepfung.oder);
    });

    test('Monate mit Kalendertag heute steht in Heute', () {
      final t = terminFuer(
        wiederkehrend(
          RhythmusEinheit.monate,
          kalendertage: [DateTime(2025, 1, 23)],
          beginnt: DateTime(2025, 1, 1),
        ),
        heute,
      )!;

      expect(t.spalte, Spalte.heute);
    });

    test('Monate mit Kalendertag 30 steht in Monat', () {
      final t = terminFuer(
        wiederkehrend(
          RhythmusEinheit.monate,
          kalendertage: [DateTime(2025, 1, 30)],
          beginnt: DateTime(2025, 1, 1),
        ),
        heute,
      )!;

      expect(t.spalte, Spalte.monat);
      expect(t.tage, [tag(juli(30))]);
    });

    test('Monate: Kalendertag der schon vorbei ist gibt null', () {
      expect(
        terminFuer(
          wiederkehrend(
            RhythmusEinheit.monate,
            kalendertage: [DateTime(2025, 1, 5)],
            beginnt: DateTime(2025, 1, 1),
          ),
          heute,
        ),
        isNull,
      );
    });

    test('Jahre mit Datum in dieser Woche steht in Woche', () {
      final t = terminFuer(
        wiederkehrend(
          RhythmusEinheit.jahre,
          kalendertage: [DateTime(2020, 7, 24)],
          beginnt: DateTime(2020, 1, 1),
        ),
        heute,
      )!;

      expect(t.spalte, Spalte.woche);
      expect(t.tage, [tag(juli(24))]);
    });

    test('Jahre mit Datum in einem anderen Monat gibt null', () {
      expect(
        terminFuer(
          wiederkehrend(
            RhythmusEinheit.jahre,
            kalendertage: [DateTime(2020, 3, 1)],
            beginnt: DateTime(2020, 1, 1),
          ),
          heute,
        ),
        isNull,
      );
    });

    test('Beginn nächsten Monat gibt null', () {
      expect(
        terminFuer(
          wiederkehrend(RhythmusEinheit.tage, beginnt: DateTime(2025, 8, 1)),
          heute,
        ),
        isNull,
      );
    });

    test('Beginn in der Zukunft im Monat bestimmt die Spalte', () {
      final t = terminFuer(
        wiederkehrend(RhythmusEinheit.tage, beginnt: juli(30)),
        heute,
      )!;

      expect(t.spalte, Spalte.monat);
    });

    test('endet am Datum: Ende gestern gibt null', () {
      expect(
        terminFuer(
          wiederkehrend(
            RhythmusEinheit.tage,
            beginnt: juli(1),
            endet: Endet.datum,
            endetAm: juli(22),
          ),
          heute,
        ),
        isNull,
      );
    });

    test('endet am Datum ist inklusive: Ende heute steht in Heute', () {
      final t = terminFuer(
        wiederkehrend(
          RhythmusEinheit.tage,
          beginnt: juli(1),
          endet: Endet.datum,
          endetAm: heute,
        ),
        heute,
      )!;

      expect(t.spalte, Spalte.heute);
      expect(t.tage, [tag(heute)]);
    });

    test('endet nach Anzahl: schon alle Vorkommen vorbei gibt null', () {
      expect(
        terminFuer(
          wiederkehrend(
            RhythmusEinheit.tage,
            beginnt: juli(21),
            endet: Endet.anzahl,
            endetAnzahl: 2,
          ),
          heute,
        ),
        isNull,
      );
    });

    test('endet nach Anzahl: das letzte Vorkommen heute zählt noch', () {
      final t = terminFuer(
        wiederkehrend(
          RhythmusEinheit.tage,
          beginnt: juli(21),
          endet: Endet.anzahl,
          endetAnzahl: 3,
        ),
        heute,
      )!;

      expect(t.spalte, Spalte.heute);
      expect(t.tage, [tag(heute)]);
    });

    test('ab_abhaken ab Beginn heute ist heute fällig', () {
      final t = terminFuer(
        wiederkehrend(
          RhythmusEinheit.wochen,
          wochentage: const [1],
          abAbhaken: true,
          beginnt: juli(10),
        ),
        heute,
      )!;

      expect(t.spalte, Spalte.heute);
    });

    test('ab_abhaken vor Beginn steht erst ab Beginn an', () {
      final t = terminFuer(
        wiederkehrend(RhythmusEinheit.tage, abAbhaken: true, beginnt: juli(25)),
        heute,
      )!;

      expect(t.spalte, Spalte.woche);
      expect(t.tage.first, tag(juli(25)));
    });

    test('ohne beginnt zählt angelegt als Start', () {
      final t = terminFuer(
        wiederkehrend(RhythmusEinheit.tage, anzahl: 3, angelegt: juli(22)),
        heute,
      )!;

      expect(t.spalte, Spalte.woche);
      expect(t.tage.first, tag(juli(25)));
    });
  });

  group('vorkommen tage', () {
    test('alle N Tage ab beginnt, nie vor beginnt', () {
      final a = wiederkehrend(
        RhythmusEinheit.tage,
        anzahl: 3,
        beginnt: juli(10),
      );

      expect(vk(a, juli(1), juli(20)), [
        juli(10),
        juli(13),
        juli(16),
        juli(19),
      ]);
    });

    test('Fenster mitten im Rhythmus bleibt auf dem Raster', () {
      final a = wiederkehrend(
        RhythmusEinheit.tage,
        anzahl: 3,
        beginnt: juli(10),
      );

      expect(vk(a, juli(14), juli(20)), [juli(16), juli(19)]);
    });

    test('von und bis sind inklusive', () {
      final a = wiederkehrend(
        RhythmusEinheit.tage,
        anzahl: 3,
        beginnt: juli(10),
      );

      expect(vk(a, juli(13), juli(19)), [juli(13), juli(16), juli(19)]);
    });

    test('Monatsgrenze wird übersprungen', () {
      final a = wiederkehrend(
        RhythmusEinheit.tage,
        anzahl: 5,
        beginnt: juli(28),
      );

      expect(vk(a, juli(28), DateTime(2025, 8, 10)), [
        juli(28),
        DateTime(2025, 8, 2),
        DateTime(2025, 8, 7),
      ]);
    });

    test('ohne beginnt und angelegt ist von der Start', () {
      final a = wiederkehrend(RhythmusEinheit.tage, anzahl: 3);

      expect(vk(a, heute, juli(31)), [juli(23), juli(26), juli(29)]);
    });

    test('angelegt zählt, wenn beginnt fehlt', () {
      final a = wiederkehrend(
        RhythmusEinheit.tage,
        anzahl: 3,
        angelegt: juli(20),
      );

      expect(vk(a, heute, juli(31)), [juli(23), juli(26), juli(29)]);
    });

    test('beginnt geht vor angelegt', () {
      final a = wiederkehrend(
        RhythmusEinheit.tage,
        anzahl: 3,
        beginnt: juli(21),
        angelegt: juli(20),
      );

      expect(vk(a, heute, juli(31)), [juli(24), juli(27), juli(30)]);
    });

    test('Uhrzeit in angelegt wird ignoriert', () {
      final a = wiederkehrend(
        RhythmusEinheit.tage,
        anzahl: 3,
        angelegt: DateTime(2025, 7, 20, 22, 15),
      );

      expect(vk(a, heute, juli(31)), [juli(23), juli(26), juli(29)]);
    });

    test('Beginn nach dem Fenster gibt keine Vorkommen', () {
      final a = wiederkehrend(RhythmusEinheit.tage, beginnt: juli(30));

      expect(vk(a, juli(1), juli(20)), isEmpty);
    });
  });

  group('vorkommen wochen', () {
    test('jede Woche an gewählten Wochentagen aufsteigend', () {
      final a = wiederkehrend(
        RhythmusEinheit.wochen,
        wochentage: const [5, 1],
        beginnt: juli(1),
      );

      expect(vk(a, juli(21), juli(31)), [juli(21), juli(25), juli(28)]);
    });

    test('N=2 Wochen nimmt nur jede zweite Woche', () {
      // Di 15.07.: Woche ab Mo 14.07. zählt, 21.07. nicht, 28.07. wieder.
      final a = wiederkehrend(
        RhythmusEinheit.wochen,
        anzahl: 2,
        wochentage: const [3, 5],
        beginnt: juli(15),
      );

      expect(vk(a, juli(1), juli(31)), [juli(16), juli(18), juli(30)]);
    });

    test('Vorkommen nie vor beginnt auch in der ersten Woche', () {
      // Mo 14.07. liegt vor dem Start Di 15.07.
      final a = wiederkehrend(
        RhythmusEinheit.wochen,
        wochentage: const [1, 3],
        beginnt: juli(15),
      );

      expect(vk(a, juli(1), juli(20)), [juli(16)]);
    });

    test('ohne Wochentage zählt der Wochentag von beginnt', () {
      final a = wiederkehrend(RhythmusEinheit.wochen, beginnt: juli(2));

      expect(vk(a, juli(1), juli(31)), [
        juli(2),
        juli(9),
        juli(16),
        juli(23),
        juli(30),
      ]);
    });

    test(
      'ohne Wochentage mit N=2 jede zweite Woche am Wochentag von beginnt',
      () {
        final a = wiederkehrend(
          RhythmusEinheit.wochen,
          anzahl: 2,
          beginnt: juli(2),
        );

        expect(vk(a, juli(1), juli(31)), [juli(2), juli(16), juli(30)]);
      },
    );

    test('Wochenraster läuft über die Monatsgrenze weiter', () {
      final a = wiederkehrend(
        RhythmusEinheit.wochen,
        anzahl: 2,
        wochentage: const [1],
        beginnt: juli(7),
      );

      // Wochen ab 07.07. (Start-Montag), 21.07., 04.08.
      expect(vk(a, juli(1), DateTime(2025, 8, 10)), [
        juli(7),
        juli(21),
        DateTime(2025, 8, 4),
      ]);
    });

    test('Sonntag ist Wochentag 7 und gehört zur Woche davor', () {
      final a = wiederkehrend(
        RhythmusEinheit.wochen,
        anzahl: 2,
        wochentage: const [7],
        beginnt: juli(14),
      );

      // Wochen ab Mo 14.07.: So 20.07. zählt, So 27.07. nicht, So 03.08. zählt.
      expect(vk(a, juli(14), DateTime(2025, 8, 10)), [
        juli(20),
        DateTime(2025, 8, 3),
      ]);
    });

    test('und oder oder ändern die Vorkommen nicht', () {
      List<DateTime> mit(Verknuepfung v) => vk(
        wiederkehrend(
          RhythmusEinheit.wochen,
          wochentage: const [6, 7],
          beginnt: juli(1),
          verknuepfung: v,
        ),
        juli(21),
        juli(31),
      );

      expect(mit(Verknuepfung.und), mit(Verknuepfung.oder));
      expect(mit(Verknuepfung.und), [juli(26), juli(27)]);
    });
  });

  group('vorkommen monate', () {
    DateTime d(int j, int m, int t) => DateTime(j, m, t);

    test('31. im Februar wird zum letzten Tag (Nicht-Schaltjahr)', () {
      final a = wiederkehrend(
        RhythmusEinheit.monate,
        kalendertage: [d(2025, 1, 31)],
        beginnt: d(2025, 1, 1),
      );

      expect(vk(a, d(2025, 2, 1), d(2025, 2, 28)), [d(2025, 2, 28)]);
    });

    test('31. im Februar des Schaltjahrs wird zum 29.', () {
      final a = wiederkehrend(
        RhythmusEinheit.monate,
        kalendertage: [d(2028, 1, 31)],
        beginnt: d(2028, 1, 1),
      );

      expect(vk(a, d(2028, 2, 1), d(2028, 2, 29)), [d(2028, 2, 29)]);
    });

    test('31. in einem 30er-Monat wird zum 30.', () {
      final a = wiederkehrend(
        RhythmusEinheit.monate,
        kalendertage: [d(2025, 1, 31)],
        beginnt: d(2025, 1, 1),
      );

      expect(vk(a, d(2025, 4, 1), d(2025, 4, 30)), [d(2025, 4, 30)]);
    });

    test('31. in einem 31er-Monat bleibt der 31.', () {
      final a = wiederkehrend(
        RhythmusEinheit.monate,
        kalendertage: [d(2025, 1, 31)],
        beginnt: d(2025, 1, 1),
      );

      expect(vk(a, d(2025, 3, 1), d(2025, 3, 31)), [d(2025, 3, 31)]);
    });

    test('29. im Nicht-Schaltjahr-Februar wird zum 28.', () {
      final a = wiederkehrend(
        RhythmusEinheit.monate,
        kalendertage: [d(2027, 1, 29)],
        beginnt: d(2027, 1, 1),
      );

      expect(vk(a, d(2027, 2, 1), d(2027, 2, 28)), [d(2027, 2, 28)]);
    });

    test('N=2 Monate nimmt jeden zweiten Monat', () {
      final a = wiederkehrend(
        RhythmusEinheit.monate,
        anzahl: 2,
        beginnt: d(2025, 1, 15),
      );

      expect(vk(a, d(2025, 1, 1), d(2025, 5, 31)), [
        d(2025, 1, 15),
        d(2025, 3, 15),
        d(2025, 5, 15),
      ]);
    });

    test('Monatsraster läuft über den Jahreswechsel', () {
      final a = wiederkehrend(
        RhythmusEinheit.monate,
        anzahl: 3,
        beginnt: d(2025, 11, 10),
      );

      expect(vk(a, d(2025, 11, 1), d(2026, 5, 31)), [
        d(2025, 11, 10),
        d(2026, 2, 10),
        d(2026, 5, 10),
      ]);
    });

    test('mehrere Kalendertage im Monat aufsteigend', () {
      final a = wiederkehrend(
        RhythmusEinheit.monate,
        kalendertage: [d(2025, 1, 20), d(2025, 1, 5)],
        beginnt: d(2025, 1, 1),
      );

      expect(vk(a, d(2025, 7, 1), d(2025, 7, 31)), [
        d(2025, 7, 5),
        d(2025, 7, 20),
      ]);
    });

    test('ohne Kalendertage zählt der Tag von beginnt', () {
      final a = wiederkehrend(RhythmusEinheit.monate, beginnt: d(2025, 1, 31));

      expect(vk(a, d(2025, 2, 1), d(2025, 3, 31)), [
        d(2025, 2, 28),
        d(2025, 3, 31),
      ]);
    });

    test('Kalendertag vor beginnt im Startmonat zählt nicht', () {
      final a = wiederkehrend(
        RhythmusEinheit.monate,
        kalendertage: [d(2025, 7, 5)],
        beginnt: d(2025, 7, 10),
      );

      expect(vk(a, d(2025, 7, 1), d(2025, 8, 31)), [d(2025, 8, 5)]);
    });
  });

  group('vorkommen jahre', () {
    DateTime d(int j, int m, int t) => DateTime(j, m, t);

    test('29.2. im Nicht-Schaltjahr 2027 wird zum 28.2.', () {
      final a = wiederkehrend(
        RhythmusEinheit.jahre,
        kalendertage: [d(2024, 2, 29)],
        beginnt: d(2024, 1, 1),
      );

      expect(vk(a, d(2027, 2, 1), d(2027, 2, 28)), [d(2027, 2, 28)]);
    });

    test('29.2. im Schaltjahr 2028 bleibt der 29.2.', () {
      final a = wiederkehrend(
        RhythmusEinheit.jahre,
        kalendertage: [d(2024, 2, 29)],
        beginnt: d(2024, 1, 1),
      );

      expect(vk(a, d(2028, 2, 1), d(2028, 2, 29)), [d(2028, 2, 29)]);
    });

    test('N=2 Jahre nimmt jedes zweite Jahr', () {
      final a = wiederkehrend(
        RhythmusEinheit.jahre,
        anzahl: 2,
        beginnt: d(2025, 7, 10),
      );

      expect(vk(a, d(2025, 1, 1), d(2028, 12, 31)), [
        d(2025, 7, 10),
        d(2027, 7, 10),
      ]);
    });

    test('Monat muss passen', () {
      final a = wiederkehrend(
        RhythmusEinheit.jahre,
        kalendertage: [d(2020, 3, 1)],
        beginnt: d(2020, 1, 1),
      );

      expect(vk(a, d(2025, 7, 1), d(2025, 7, 31)), isEmpty);
      expect(vk(a, d(2025, 3, 1), d(2025, 3, 31)), [d(2025, 3, 1)]);
    });

    test('Vorkommen im Startjahr vor beginnt zählt nicht', () {
      final a = wiederkehrend(
        RhythmusEinheit.jahre,
        kalendertage: [d(2025, 3, 1)],
        beginnt: d(2025, 7, 1),
      );

      expect(vk(a, d(2025, 1, 1), d(2026, 12, 31)), [d(2026, 3, 1)]);
    });
  });

  group('vorkommen Ende und ab_abhaken', () {
    test('endet am Datum ist inklusive', () {
      final a = wiederkehrend(
        RhythmusEinheit.tage,
        beginnt: juli(1),
        endet: Endet.datum,
        endetAm: juli(25),
      );

      expect(vk(a, juli(23), juli(31)), [juli(23), juli(24), juli(25)]);
    });

    test('endet nach Anzahl zählt ab Start, auch wenn von später liegt', () {
      final a = wiederkehrend(
        RhythmusEinheit.tage,
        anzahl: 2,
        beginnt: juli(1),
        endet: Endet.anzahl,
        endetAnzahl: 13,
      );

      // Vorkommen 1,3,...,25 (13 Stück); von = 23 sieht nur noch 23 und 25.
      expect(vk(a, juli(23), juli(31)), [juli(23), juli(25)]);
    });

    test('endet nach Anzahl 1 gibt genau das erste Vorkommen', () {
      final a = wiederkehrend(
        RhythmusEinheit.tage,
        beginnt: juli(23),
        endet: Endet.anzahl,
        endetAnzahl: 1,
      );

      expect(vk(a, juli(1), juli(31)), [juli(23)]);
    });

    test('endet nie ist unbegrenzt', () {
      final a = wiederkehrend(RhythmusEinheit.tage, beginnt: juli(1));

      expect(vk(a, juli(1), juli(31)), hasLength(31));
    });

    test('ab_abhaken: jeder Tag ab Start, Rhythmus ignoriert', () {
      final a = wiederkehrend(
        RhythmusEinheit.tage,
        anzahl: 5,
        beginnt: juli(29),
        abAbhaken: true,
      );

      expect(vk(a, juli(27), juli(31)), [juli(29), juli(30), juli(31)]);
    });

    test('ab_abhaken respektiert endet am Datum', () {
      final a = wiederkehrend(
        RhythmusEinheit.wochen,
        beginnt: juli(29),
        abAbhaken: true,
        endet: Endet.datum,
        endetAm: juli(30),
      );

      expect(vk(a, juli(27), juli(31)), [juli(29), juli(30)]);
    });
  });
}
