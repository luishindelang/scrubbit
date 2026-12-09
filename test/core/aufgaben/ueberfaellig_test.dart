import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/termin.dart';
import 'package:scrubbit/core/aufgaben/ueberfaellig.dart';

void main() {
  DateTimeRange tag(int d) =>
      DateTimeRange(start: DateTime(2025, 7, d), end: DateTime(2025, 7, d));

  Aufgabe aufgabe({TimeOfDay? von, TimeOfDay? bis}) => Aufgabe(
    householdId: 'a',
    emoji: '🧹',
    titel: 'Fegen',
    art: Art.einmalig,
    tage: [tag(23)],
    uhrzeitVon: von,
    uhrzeitBis: bis,
  );

  Termin heute([List<DateTimeRange>? tage]) =>
      Termin(spalte: Spalte.heute, tage: tage ?? [tag(23)]);

  const zwoelf = TimeOfDay(hour: 12, minute: 0);
  const vierzehn = TimeOfDay(hour: 14, minute: 0);

  test('Fenster bis 14:00 vorbei ist überfällig', () {
    final a = aufgabe(von: zwoelf, bis: vierzehn);

    expect(istUeberfaellig(a, heute(), DateTime(2025, 7, 23, 15)), isTrue);
  });

  test('vor dem Fensterende ist nicht überfällig', () {
    final a = aufgabe(von: zwoelf, bis: vierzehn);

    expect(istUeberfaellig(a, heute(), DateTime(2025, 7, 23, 13, 59)), isFalse);
  });

  test('nur uhrzeitVon gilt als Ende: 14:01 überfällig', () {
    final a = aufgabe(von: vierzehn);

    expect(istUeberfaellig(a, heute(), DateTime(2025, 7, 23, 14, 1)), isTrue);
  });

  test('nur uhrzeitVon gilt als Ende: 13:59 nicht überfällig', () {
    final a = aufgabe(von: vierzehn);

    expect(istUeberfaellig(a, heute(), DateTime(2025, 7, 23, 13, 59)), isFalse);
  });

  test('fensterEnde nimmt uhrzeitBis vor uhrzeitVon', () {
    expect(fensterEnde(aufgabe(von: zwoelf, bis: vierzehn)), vierzehn);
    expect(fensterEnde(aufgabe(von: zwoelf)), zwoelf);
    expect(fensterEnde(aufgabe()), isNull);
  });

  test('ohne Uhrzeit ist nichts überfällig', () {
    expect(
      istUeberfaellig(aufgabe(), heute(), DateTime(2025, 7, 23, 23, 59)),
      isFalse,
    );
  });

  test('Termin in Spalte Woche ist nicht überfällig', () {
    final a = aufgabe(bis: vierzehn);
    final t = Termin(spalte: Spalte.woche, tage: [tag(25)]);

    expect(istUeberfaellig(a, t, DateTime(2025, 7, 23, 15)), isFalse);
  });

  test('Termin in Spalte Monat ist nicht überfällig', () {
    final a = aufgabe(bis: vierzehn);
    final t = Termin(spalte: Spalte.monat, tage: [tag(30)]);

    expect(istUeberfaellig(a, t, DateTime(2025, 7, 23, 15)), isFalse);
  });

  test('Spanne, die morgen endet, ist nicht überfällig', () {
    final a = aufgabe(bis: vierzehn);
    final t = heute([
      DateTimeRange(start: DateTime(2025, 7, 23), end: DateTime(2025, 7, 24)),
    ]);

    expect(istUeberfaellig(a, t, DateTime(2025, 7, 23, 15)), isFalse);
  });
}
