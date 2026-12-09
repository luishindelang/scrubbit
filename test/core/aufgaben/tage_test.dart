import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/tage.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';

void main() {
  DateTime dez(int tag) => DateTime(2026, 12, tag);
  DateTimeRange spanne(int von, int bis) =>
      DateTimeRange(start: dez(von), end: dez(bis));
  // Ein Dienstag mit Uhrzeit, die im Ergebnis nicht auftauchen darf.
  final heute = DateTime(2026, 12, 8, 15, 30);

  test('heute ergibt genau den heutigen Tag', () {
    expect(tageFuer(Wann.heute, heute: heute), [spanne(8, 8)]);
  });

  test('morgen ergibt genau den nächsten Tag', () {
    expect(tageFuer(Wann.morgen, heute: heute), [spanne(9, 9)]);
  });

  test('woche ohne Wochentage ist Montag bis Sonntag', () {
    expect(tageFuer(Wann.woche, heute: heute), [spanne(7, 13)]);
  });

  test('woche mit Wochentagen ergibt Einzeltage dieser Woche', () {
    expect(
      tageFuer(
        Wann.woche,
        heute: heute,
        wochentage: {DateTime.friday, DateTime.monday},
      ),
      [spanne(7, 7), spanne(11, 11)],
    );
  });

  test('monat ohne Auswahl ist der ganze Monat', () {
    expect(tageFuer(Wann.monat, heute: heute), [spanne(1, 31)]);
  });

  test('datum ergibt Tage und Spannen nach Start sortiert', () {
    expect(
      tageFuer(
        Wann.datum,
        heute: heute,
        auswahl: DatumsAuswahl(
          tage: {dez(20), dez(10)},
          spannen: [spanne(12, 14)],
        ),
      ),
      [spanne(10, 10), spanne(12, 14), spanne(20, 20)],
    );
  });

  test('datum ohne Auswahl ist leer', () {
    expect(tageFuer(Wann.datum, heute: heute), isEmpty);
  });
}
