import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';

void main() {
  DateTime dez(int tag) => DateTime(2026, 12, tag);

  final aufgabe = Aufgabe(
    householdId: 'a',
    emoji: '🧹',
    titel: 'Fegen',
    art: Art.wiederkehrend,
    wichtig: true,
    kategorieId: 'k1',
    punkte: 3,
    nutzer: const ['u1', 'u2'],
    werModus: WerModus.alle,
    notiz: 'gründlich',
    wann: Wann.datum,
    tage: [DateTimeRange(start: dez(8), end: dez(8))],
    verknuepfung: Verknuepfung.oder,
    rhythmusAnzahl: 2,
    rhythmusEinheit: RhythmusEinheit.wochen,
    wochentage: const [1, 3],
    kalendertage: [dez(24)],
    abAbhaken: true,
    beginnt: dez(1),
    endet: Endet.datum,
    endetAnzahl: 5,
    endetAm: dez(31),
    uhrzeitVon: const TimeOfDay(hour: 7, minute: 5),
    uhrzeitBis: const TimeOfDay(hour: 18, minute: 0),
    geloescht: true,
  );

  const spalten = {
    'household_id': 'a',
    'emoji': '🧹',
    'titel': 'Fegen',
    'art': 'wiederkehrend',
    'wichtig': true,
    'kategorie_id': 'k1',
    'punkte': 3,
    'nutzer': ['u1', 'u2'],
    'wer_modus': 'alle',
    'notiz': 'gründlich',
    'wann': 'datum',
    'tage': ['[2026-12-08,2026-12-09)'],
    'verknuepfung': 'oder',
    'rhythmus_anzahl': 2,
    'rhythmus_einheit': 'wochen',
    'wochentage': [1, 3],
    'kalendertage': ['2026-12-24'],
    'ab_abhaken': true,
    'beginnt': '2026-12-01',
    'endet': 'datum',
    'endet_anzahl': 5,
    'endet_am': '2026-12-31',
    'uhrzeit_von': '07:05:00',
    'uhrzeit_bis': '18:00:00',
    'geloescht': true,
  };

  test('toJson schreibt genau die Tabellenspalten ohne id', () {
    expect(aufgabe.toJson(), spalten);
  });

  test('fromJson liest alle Spalten wieder ein', () {
    final gelesen = Aufgabe.fromJson({
      ...spalten,
      'id': 't1',
      'created_at': '2026-12-08T10:00:00Z',
    });

    expect(gelesen.id, 't1');
    expect(gelesen.toJson(), spalten);
  });

  test('daterange [a,b) wird mit inklusivem Ende gelesen', () {
    final gelesen = Aufgabe.fromJson({
      ...spalten,
      'id': 't1',
      'tage': ['[2026-12-30,2027-01-02)'],
    });

    expect(gelesen.tage, [
      DateTimeRange(start: dez(30), end: DateTime(2027, 1, 1)),
    ]);
  });

  test('fromJson liest created_at als angelegt', () {
    final gelesen = Aufgabe.fromJson({
      ...spalten,
      'id': 't1',
      'created_at': '2026-12-08T10:00:00Z',
    });

    expect(gelesen.angelegt, isNotNull);
    expect(gelesen.angelegt!.year, 2026);
    expect(gelesen.angelegt!.month, 12);
  });

  test('fromJson ohne created_at lässt angelegt leer', () {
    expect(Aufgabe.fromJson({...spalten, 'id': 't1'}).angelegt, isNull);
  });

  test('toJson schreibt angelegt nicht', () {
    final mit = Aufgabe(
      householdId: 'a',
      emoji: '🧹',
      titel: 'Fegen',
      art: Art.einmalig,
      angelegt: dez(1),
    );

    expect(mit.toJson().containsKey('created_at'), isFalse);
    expect(mit.toJson().containsKey('angelegt'), isFalse);
  });

  test('verknuepfung zeitspannen wird als null gelesen', () {
    final gelesen = Aufgabe.fromJson({
      ...spalten,
      'id': 't1',
      'verknuepfung': 'zeitspannen',
    });

    expect(gelesen.verknuepfung, isNull);
  });
}
