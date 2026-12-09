import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';

void main() {
  Map<String, dynamic> zeile(
    String id,
    String titel, {
    bool geloescht = false,
  }) => {
    'id': id,
    'household_id': 'a',
    'emoji': '🧹',
    'titel': titel,
    'art': 'einmalig',
    'wichtig': false,
    'kategorie_id': null,
    'punkte': 1,
    'nutzer': <String>[],
    'wer_modus': 'einer',
    'notiz': null,
    'wann': null,
    'tage': <String>[],
    'verknuepfung': null,
    'rhythmus_anzahl': null,
    'rhythmus_einheit': null,
    'wochentage': <int>[],
    'kalendertage': <String>[],
    'ab_abhaken': false,
    'beginnt': null,
    'endet': 'nie',
    'endet_anzahl': null,
    'endet_am': null,
    'uhrzeit_von': null,
    'uhrzeit_bis': null,
    'geloescht': geloescht,
    'created_at': '2026-12-08T10:00:00Z',
  };

  test('ausZeilen wandelt jede Zeile in eine Aufgabe', () {
    final liste = AufgabenRepository.ausZeilen([
      zeile('t1', 'Fegen'),
      zeile('t2', 'Kochen'),
    ]);

    expect(liste, everyElement(isA<Aufgabe>()));
    expect(liste.map((a) => a.titel), ['Fegen', 'Kochen']);
    expect(liste.first.id, 't1');
    expect(liste.first.angelegt, isNotNull);
  });

  test('ausZeilen lässt gelöschte Zeilen weg', () {
    final liste = AufgabenRepository.ausZeilen([
      zeile('t1', 'Fegen'),
      zeile('t2', 'Weg', geloescht: true),
    ]);

    expect(liste.map((a) => a.titel), ['Fegen']);
  });

  test('ausZeilen ohne Zeilen gibt eine leere Liste', () {
    expect(AufgabenRepository.ausZeilen(const []), isEmpty);
  });
}
