import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/termin.dart';
import 'package:scrubbit/core/aufgaben/verschiebung.dart';
import 'package:scrubbit/features/start/domain/start_spalten.dart';

void main() {
  // Mittwoch 23.07.2025.
  final heute = DateTime(2025, 7, 23);
  final aufgabe = Aufgabe(
    id: 't1',
    householdId: 'a',
    emoji: '🧹',
    titel: 'Fegen',
    art: Art.einmalig,
    tage: [DateTimeRange(start: heute, end: heute)],
  );

  Verschiebung auf(int tag) => Verschiebung(
    householdId: 'a',
    aufgabeId: 't1',
    von: heute,
    auf: DateTime(2025, 7, tag),
  );

  List<String> titel(Map<Spalte, List<StartEintrag>> s, Spalte spalte) => [
    for (final e in s[spalte]!) e.aufgabe.titel,
  ];

  test('Verschiebung auf Freitag bringt die Aufgabe von Heute nach Woche', () {
    final s = startSpalten([aufgabe], heute: heute, verschiebungen: [auf(25)]);

    expect(titel(s, Spalte.heute), isEmpty);
    expect(titel(s, Spalte.woche), ['Fegen']);
  });

  test('Verschiebung auf den 30. bringt die Aufgabe nach Monat', () {
    final s = startSpalten([aufgabe], heute: heute, verschiebungen: [auf(30)]);

    expect(titel(s, Spalte.heute), isEmpty);
    expect(titel(s, Spalte.monat), ['Fegen']);
  });
}
