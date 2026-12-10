import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/kalender_tage.dart';
import 'package:scrubbit/core/aufgaben/termin.dart';
import 'package:scrubbit/core/aufgaben/verschiebung.dart';
import 'package:scrubbit/core/erledigungen/erledigung.dart';

void main() {
  // Heute Mittwoch 23.07.2025; Woche bis So 27.07., Monatsende 31.07.
  final heute = DateTime(2025, 7, 23);
  DateTime juli(int tag) => DateTime(2025, 7, tag);

  Aufgabe einmalig(String id, int von, [int? bis]) => Aufgabe(
    id: id,
    householdId: 'a',
    emoji: '🧹',
    titel: id,
    art: Art.einmalig,
    tage: [DateTimeRange(start: juli(von), end: juli(bis ?? von))],
  );

  Aufgabe wiederkehrend(String id, {int anzahl = 1}) => Aufgabe(
    id: id,
    householdId: 'a',
    emoji: '🧹',
    titel: id,
    art: Art.wiederkehrend,
    rhythmusAnzahl: anzahl,
    rhythmusEinheit: RhythmusEinheit.tage,
    beginnt: juli(1),
  );

  Map<DateTime, List<TagesEintrag>> rechne(
    List<Aufgabe> aufgaben, {
    int von = 1,
    int bis = 31,
    List<Verschiebung> verschiebungen = const [],
    List<Erledigung> erledigungen = const [],
  }) => vorkommenProTag(
    aufgaben,
    von: juli(von),
    bis: juli(bis),
    heute: heute,
    verschiebungen: verschiebungen,
    erledigungen: erledigungen,
  );

  Erledigung erledigt(String id, DateTime tag) => Erledigung(
    householdId: 'a',
    aufgabeId: id,
    wer: const ['u1'],
    erledigtAm: DateTime.utc(2025, 7, 23, 8),
    punkte: 1,
    geplant: DateTimeRange(start: tag, end: tag),
  );

  test('täglich wiederkehrend: je Tag ein Eintrag, Grenzen inklusive', () {
    final m = rechne([wiederkehrend('w')], von: 21, bis: 25);

    expect(m.keys.toList()..sort(), [for (var d = 21; d <= 25; d++) juli(d)]);
    expect(m.values.every((l) => l.length == 1), isTrue);
  });

  test('verschobenes Vorkommen steht am Zieltag, nicht am Ursprungstag', () {
    // Vorkommen: 23., 25., 27.
    final m = rechne(
      [wiederkehrend('w', anzahl: 2)],
      von: 23,
      bis: 28,
      verschiebungen: [
        Verschiebung(
          householdId: 'a',
          aufgabeId: 'w',
          von: juli(25),
          auf: juli(26),
        ),
      ],
    );

    expect(m.keys.toList()..sort(), [juli(23), juli(26), juli(27)]);
    expect(m[juli(26)]!.single.termin.von, juli(25));
  });

  test('erledigter Einzeltag fehlt', () {
    final m = rechne(
      [einmalig('e', 23)],
      erledigungen: [erledigt('e', juli(23))],
    );

    expect(m, isEmpty);
  });

  test('erledigtes wiederkehrendes Vorkommen fehlt, die anderen bleiben', () {
    final m = rechne(
      [wiederkehrend('w')],
      von: 22,
      bis: 24,
      erledigungen: [erledigt('w', juli(23))],
    );

    expect(m.keys.toList()..sort(), [juli(22), juli(24)]);
  });

  test('Erledigung mit UTC-Mitternacht blendet den lokalen Tag aus', () {
    final utc = DateTime.utc(2025, 7, 23);
    final m = rechne(
      [wiederkehrend('w')],
      von: 22,
      bis: 24,
      erledigungen: [erledigt('w', utc)],
    );

    expect(m.containsKey(juli(23)), isFalse);
    expect(m.containsKey(juli(22)), isTrue);
  });

  test('einmalige Spanne Mi–Fr ergibt drei Tage', () {
    final m = rechne([einmalig('s', 23, 25)]);

    expect(m.keys.toList()..sort(), [juli(23), juli(24), juli(25)]);
  });

  test('Verschiebung macht aus einer Spanne einen Tag', () {
    final m = rechne(
      [einmalig('s', 23, 25)],
      verschiebungen: [
        Verschiebung(
          householdId: 'a',
          aufgabeId: 's',
          von: juli(23),
          auf: juli(28),
        ),
      ],
    );

    expect(m.keys.toList(), [juli(28)]);
  });

  test('ganze Woche steht nur am letzten Tag der Spanne', () {
    final a = Aufgabe(
      id: 'wo',
      householdId: 'a',
      emoji: '🧹',
      titel: 'wo',
      art: Art.einmalig,
      wann: Wann.woche,
      tage: [DateTimeRange(start: juli(21), end: juli(27))],
    );

    expect(rechne([a]).keys.toList(), [juli(27)]);
  });

  test('ganzer Monat steht nur am letzten Tag des Monats', () {
    final a = Aufgabe(
      id: 'mo',
      householdId: 'a',
      emoji: '🧹',
      titel: 'mo',
      art: Art.einmalig,
      wann: Wann.monat,
      tage: [DateTimeRange(start: juli(1), end: juli(31))],
    );

    expect(rechne([a]).keys.toList(), [juli(31)]);
  });

  test('Vergangenheit zählt mit', () {
    expect(rechne([einmalig('v', 10)]).keys.toList(), [juli(10)]);
  });

  test('Tage nach bis zählen nicht', () {
    final m = rechne([einmalig('n', 30)], bis: 29);

    expect(m, isEmpty);
  });

  test('istTaeglich gilt nur für alle 1 Tag', () {
    expect(istTaeglich(wiederkehrend('a')), isTrue);
    expect(istTaeglich(wiederkehrend('b', anzahl: 2)), isFalse);
    expect(istTaeglich(einmalig('c', 23)), isFalse);
    final woechentlich = Aufgabe(
      householdId: 'a',
      emoji: '🧹',
      titel: 'x',
      art: Art.wiederkehrend,
      rhythmusAnzahl: 1,
      rhythmusEinheit: RhythmusEinheit.wochen,
    );
    expect(istTaeglich(woechentlich), isFalse);
  });

  test('termin.spalte ist relativ zu heute', () {
    final m = rechne([einmalig('h', 23), einmalig('w', 25), einmalig('m', 30)]);

    expect(m[juli(23)]!.single.termin.spalte, Spalte.heute);
    expect(m[juli(25)]!.single.termin.spalte, Spalte.woche);
    expect(m[juli(30)]!.single.termin.spalte, Spalte.monat);
  });

  group('mitErledigten', () {
    Map<DateTime, List<TagesEintrag>> mit(
      List<Aufgabe> aufgaben, {
      int von = 1,
      int bis = 31,
      List<Verschiebung> verschiebungen = const [],
      List<Erledigung> erledigungen = const [],
      bool mitErledigten = true,
    }) => vorkommenProTag(
      aufgaben,
      von: juli(von),
      bis: juli(bis),
      heute: heute,
      verschiebungen: verschiebungen,
      erledigungen: erledigungen,
      mitErledigten: mitErledigten,
    );

    test('mitErledigten false lässt Erledigte weg', () {
      final m = mit(
        [wiederkehrend('w'), einmalig('e', 23)],
        von: 22,
        bis: 24,
        erledigungen: [erledigt('w', juli(23)), erledigt('e', juli(23))],
        mitErledigten: false,
      );

      expect(m.containsKey(juli(23)), isFalse);
      expect(
        m.values.expand((l) => l).every((e) => e.erledigt == false),
        isTrue,
      );
    });

    test('wiederkehrend: Erledigter Tag bleibt mit erledigt, andere nicht', () {
      final m = mit(
        [wiederkehrend('w')],
        von: 22,
        bis: 24,
        erledigungen: [erledigt('w', juli(23))],
      );

      expect(m.keys.toList()..sort(), [juli(22), juli(23), juli(24)]);
      expect(m[juli(23)]!.single.erledigt, isTrue);
      expect(m[juli(22)]!.single.erledigt, isFalse);
      expect(m[juli(24)]!.single.erledigt, isFalse);
    });

    test('einmalig mit Erledigung hat erledigt = true', () {
      final m = mit(
        [einmalig('e', 23)],
        erledigungen: [erledigt('e', juli(23))],
      );

      expect(m[juli(23)]!.single.erledigt, isTrue);
    });

    test('verschobenes Vorkommen steht am neuen Tag', () {
      final m = mit(
        [wiederkehrend('w', anzahl: 2)],
        von: 23,
        bis: 28,
        verschiebungen: [
          Verschiebung(
            householdId: 'a',
            aufgabeId: 'w',
            von: juli(25),
            auf: juli(26),
          ),
        ],
        erledigungen: [erledigt('w', juli(26))],
      );

      expect(m.containsKey(juli(25)), isFalse);
      expect(m[juli(26)]!.single.erledigt, isTrue);
      expect(m[juli(26)]!.single.termin.von, juli(25));
    });
  });
}
