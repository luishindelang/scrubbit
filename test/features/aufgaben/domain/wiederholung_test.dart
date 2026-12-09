import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/features/aufgaben/domain/wiederholung.dart';

void main() {
  DateTime dez(int tag) => DateTime(2026, 12, tag);

  const basis = Aufgabe(
    householdId: 'a',
    emoji: '🧹',
    titel: 'Fegen',
    art: Art.einmalig,
    punkte: 3,
    wann: Wann.heute,
  );

  test('wendeAn füllt bei Tagen, Wochen und Monaten die passenden Spalten', () {
    final tage = Wiederholung(
      anzahl: 3,
      abAbhaken: true,
      beginnt: dez(10),
      endet: Endet.datum,
      endetAm: dez(20),
    ).wendeAn(basis);
    final wochen = const Wiederholung(
      anzahl: 2,
      einheit: RhythmusEinheit.wochen,
      anWochentagen: true,
      wochentage: {4, 1},
      wochenVerknuepfung: Verknuepfung.und,
      endet: Endet.anzahl,
      endetAnzahl: 5,
    ).wendeAn(basis);
    final monate = Wiederholung(
      einheit: RhythmusEinheit.monate,
      kalender: DatumsAuswahl(
        tage: {dez(15), dez(3)},
        verknuepfung: Verknuepfung.oder,
      ),
    ).wendeAn(basis);

    expect(
      (tage.householdId, tage.emoji, tage.titel, tage.punkte),
      ('a', '🧹', 'Fegen', 3),
    );
    expect((tage.art, tage.wann), (Art.wiederkehrend, null));
    expect(tage.tage, isEmpty);
    expect(
      (tage.rhythmusAnzahl, tage.rhythmusEinheit, tage.abAbhaken),
      (3, RhythmusEinheit.tage, true),
    );
    expect(
      (tage.beginnt, tage.endet, tage.endetAm, tage.endetAnzahl),
      (dez(10), Endet.datum, dez(20), null),
    );

    expect(wochen.rhythmusEinheit, RhythmusEinheit.wochen);
    expect(wochen.wochentage, unorderedEquals([1, 4]));
    expect(wochen.verknuepfung, Verknuepfung.und);
    expect(
      (wochen.endet, wochen.endetAnzahl, wochen.endetAm),
      (Endet.anzahl, 5, null),
    );

    expect(monate.rhythmusEinheit, RhythmusEinheit.monate);
    expect(monate.kalendertage, [dez(3), dez(15)]);
    expect(monate.verknuepfung, Verknuepfung.oder);
  });

  test('wendeAn speichert nicht passende Werte nicht', () {
    final a = Wiederholung(
      anWochentagen: true,
      wochentage: const {1, 4},
      wochenVerknuepfung: Verknuepfung.und,
      kalender: DatumsAuswahl(
        tage: {dez(3), dez(15)},
        verknuepfung: Verknuepfung.oder,
      ),
      endetAnzahl: 7,
      endetAm: dez(20),
    ).wendeAn(basis);

    expect(a.wochentage, isEmpty);
    expect(a.kalendertage, isEmpty);
    expect([
      a.verknuepfung,
      a.endetAnzahl,
      a.endetAm,
      a.beginnt,
    ], everyElement(isNull));
  });

  test('vollstaendig sperrt fehlende Tage, Verknüpfung und Enddatum', () {
    const wochen = Wiederholung(
      einheit: RhythmusEinheit.wochen,
      anWochentagen: true,
    );

    expect(
      [
        const Wiederholung(),
        const Wiederholung(anzahl: 0),
        wochen,
        wochen.copyWith(wochentage: {1}),
        wochen.copyWith(wochentage: {1, 4}),
        wochen.copyWith(
          wochentage: {1, 4},
          wochenVerknuepfung: Verknuepfung.oder,
        ),
        Wiederholung(
          einheit: RhythmusEinheit.monate,
          kalender: DatumsAuswahl(tage: {dez(3), dez(15)}),
        ),
        const Wiederholung(endet: Endet.datum),
        Wiederholung(beginnt: dez(10), endet: Endet.datum, endetAm: dez(9)),
        Wiederholung(beginnt: dez(10), endet: Endet.datum, endetAm: dez(10)),
      ].map((w) => w.vollstaendig),
      [true, false, false, true, false, true, false, false, false, true],
    );
  });

  test('gleicher Tag in zwei Monaten zählt bei Monaten nur einmal', () {
    final wert = Wiederholung(
      einheit: RhythmusEinheit.monate,
      kalender: DatumsAuswahl(
        tage: {DateTime(2026, 12, 3), DateTime(2027, 1, 3)},
      ),
    );
    const basis = Aufgabe(
      householdId: 'a',
      emoji: '🧹',
      titel: 'Fegen',
      art: Art.einmalig,
    );

    expect(wert.vollstaendig, isTrue);
    expect(wert.wendeAn(basis).kalendertage.map((t) => t.day), [3]);
    expect(
      wert.copyWith(einheit: RhythmusEinheit.jahre).vollstaendig,
      isFalse,
      reason: 'bei Jahren sind es zwei Termine ohne UND/ODER',
    );
  });

  group('vonAufgabe', () {
    test('Tage mit Beginn, Enddatum und abAbhaken laufen im Kreis', () {
      final a = Wiederholung(
        anzahl: 3,
        abAbhaken: true,
        beginnt: dez(10),
        endet: Endet.datum,
        endetAm: dez(20),
      ).wendeAn(basis);

      final w = Wiederholung.vonAufgabe(a);

      expect(
        (w.anzahl, w.einheit, w.abAbhaken),
        (3, RhythmusEinheit.tage, true),
      );
      expect((w.beginnt, w.endet, w.endetAm), (dez(10), Endet.datum, dez(20)));
    });

    test('Wochen bringen Wochentage und Verknüpfung zurück', () {
      final a = const Wiederholung(
        anzahl: 2,
        einheit: RhythmusEinheit.wochen,
        anWochentagen: true,
        wochentage: {4, 1},
        wochenVerknuepfung: Verknuepfung.und,
      ).wendeAn(basis);

      final w = Wiederholung.vonAufgabe(a);

      expect((w.anzahl, w.einheit), (2, RhythmusEinheit.wochen));
      expect(w.anWochentagen, isTrue);
      expect(w.wochentage, {1, 4});
      expect(w.wochenVerknuepfung, Verknuepfung.und);
      expect(w.vollstaendig, isTrue);
    });

    test('Wochen ohne Wochentage bleiben ohne anWochentagen', () {
      final a = const Wiederholung(
        einheit: RhythmusEinheit.wochen,
      ).wendeAn(basis);

      expect(Wiederholung.vonAufgabe(a).anWochentagen, isFalse);
    });

    test('Monate bringen Kalendertage und Verknüpfung zurück', () {
      final a = Wiederholung(
        einheit: RhythmusEinheit.monate,
        kalender: DatumsAuswahl(
          tage: {dez(15), dez(3)},
          verknuepfung: Verknuepfung.oder,
        ),
      ).wendeAn(basis);

      final w = Wiederholung.vonAufgabe(a);

      expect(w.einheit, RhythmusEinheit.monate);
      expect(w.kalender.tage, {dez(3), dez(15)});
      expect(w.kalender.verknuepfung, Verknuepfung.oder);
      expect(w.vollstaendig, isTrue);
    });

    test('Jahre bringen Kalendertage zurück', () {
      final a = Wiederholung(
        einheit: RhythmusEinheit.jahre,
        kalender: DatumsAuswahl(tage: {dez(24)}),
      ).wendeAn(basis);

      final w = Wiederholung.vonAufgabe(a);

      expect(w.einheit, RhythmusEinheit.jahre);
      expect(w.kalender.tage, {dez(24)});
    });

    test('Ende nach Anzahl bringt die Anzahl zurück', () {
      final a = const Wiederholung(
        endet: Endet.anzahl,
        endetAnzahl: 5,
      ).wendeAn(basis);

      final w = Wiederholung.vonAufgabe(a);

      expect((w.endet, w.endetAnzahl), (Endet.anzahl, 5));
    });

    test('wendeAn behält die id der Aufgabe', () {
      final mitId = Aufgabe(
        id: 'x1',
        householdId: 'a',
        emoji: '🧹',
        titel: 'Fegen',
        art: Art.einmalig,
      );

      expect(const Wiederholung().wendeAn(mitId).id, 'x1');
    });
  });
}
