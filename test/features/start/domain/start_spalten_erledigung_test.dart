import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/termin.dart';
import 'package:scrubbit/core/erledigungen/erledigung.dart';
import 'package:scrubbit/features/start/domain/start_spalten.dart';

void main() {
  final heute = DateTime(2025, 7, 23);
  Aufgabe aufgabe(String id, String titel) => Aufgabe(
    id: id,
    householdId: 'a',
    emoji: '🧹',
    titel: titel,
    art: Art.einmalig,
    tage: [DateTimeRange(start: heute, end: heute)],
  );

  test('startSpalten blendet die erledigte Aufgabe aus', () {
    final s = startSpalten(
      [aufgabe('t1', 'Fegen'), aufgabe('t2', 'Kochen')],
      heute: heute,
      erledigungen: [
        Erledigung(
          householdId: 'a',
          aufgabeId: 't1',
          wer: const ['u1'],
          erledigtAm: DateTime.utc(2025, 7, 23, 8),
          punkte: 1,
        ),
      ],
    );

    expect([for (final e in s[Spalte.heute]!) e.aufgabe.titel], ['Kochen']);
  });
}
