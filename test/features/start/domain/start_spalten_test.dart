import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/termin.dart';
import 'package:scrubbit/features/start/domain/start_spalten.dart';

void main() {
  // Mittwoch 23.07.2025.
  final heute = DateTime(2025, 7, 23);
  DateTimeRange tag(int t) {
    final d = DateTime(2025, 7, t);
    return DateTimeRange(start: d, end: d);
  }

  Aufgabe aufgabe(
    String titel, {
    int tagImJuli = 23,
    List<String> nutzer = const [],
    bool wichtig = false,
    TimeOfDay? von,
  }) => Aufgabe(
    householdId: 'a',
    emoji: '🧹',
    titel: titel,
    art: Art.einmalig,
    tage: [tag(tagImJuli)],
    nutzer: nutzer,
    wichtig: wichtig,
    uhrzeitVon: von,
  );

  List<String> titel(Map<Spalte, List<StartEintrag>> s, Spalte spalte) => [
    for (final e in s[spalte]!) e.aufgabe.titel,
  ];

  test('alle drei Spalten sind auch ohne Aufgaben vorhanden', () {
    final s = startSpalten(const [], heute: heute);

    expect(s.keys, containsAll(Spalte.values));
    expect(s.values.every((l) => l.isEmpty), isTrue);
  });

  test('Aufgaben landen in der Spalte ihres Termins', () {
    final s = startSpalten([
      aufgabe('H'),
      aufgabe('W', tagImJuli: 25),
      aufgabe('M', tagImJuli: 30),
    ], heute: heute);

    expect(titel(s, Spalte.heute), ['H']);
    expect(titel(s, Spalte.woche), ['W']);
    expect(titel(s, Spalte.monat), ['M']);
    expect(s[Spalte.woche]!.single.termin.spalte, Spalte.woche);
  });

  test('vergangene Aufgaben erscheinen nirgends', () {
    final s = startSpalten([aufgabe('Alt', tagImJuli: 20)], heute: heute);

    expect(s.values.every((l) => l.isEmpty), isTrue);
  });

  test('ohne nutzerId werden alle gezeigt', () {
    final s = startSpalten([
      aufgabe('A', nutzer: ['u1']),
      aufgabe('B', nutzer: ['u2']),
    ], heute: heute);

    expect(titel(s, Spalte.heute), ['A', 'B']);
  });

  test('Filter zeigt eigene und Aufgaben für alle, nicht fremde', () {
    final s = startSpalten(
      [
        aufgabe('Eigene', nutzer: ['u1']),
        aufgabe('Fremde', nutzer: ['u2']),
        aufgabe('Alle'),
        aufgabe('Beide', nutzer: ['u2', 'u1']),
      ],
      heute: heute,
      nutzerId: 'u1',
    );

    expect(titel(s, Spalte.heute), ['Alle', 'Beide', 'Eigene']);
  });

  test('wichtige stehen oben, danach Uhrzeit, danach Titel', () {
    final s = startSpalten([
      aufgabe('Zebra'),
      aufgabe('Spät', von: const TimeOfDay(hour: 17, minute: 0)),
      aufgabe('Früh', von: const TimeOfDay(hour: 8, minute: 30)),
      aufgabe('apfel'),
      aufgabe('Wichtig Z', wichtig: true),
      aufgabe(
        'Wichtig Mittag',
        wichtig: true,
        von: const TimeOfDay(hour: 12, minute: 0),
      ),
    ], heute: heute);

    expect(titel(s, Spalte.heute), [
      'Wichtig Mittag',
      'Wichtig Z',
      'Früh',
      'Spät',
      'apfel',
      'Zebra',
    ]);
  });

  test('Titel werden ohne Groß-/Kleinschreibung sortiert', () {
    final s = startSpalten([
      aufgabe('banane'),
      aufgabe('Apfel'),
      aufgabe('Citrone'),
    ], heute: heute);

    expect(titel(s, Spalte.heute), ['Apfel', 'banane', 'Citrone']);
  });
}
