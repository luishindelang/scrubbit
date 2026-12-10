import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';

import 'fake_aufgaben_repository.dart';

void main() {
  Aufgabe a(String id, String titel) => Aufgabe(
    id: id,
    householdId: 'a',
    emoji: '🧹',
    titel: titel,
    art: Art.einmalig,
  );

  test('vorlagenDistinct behält je Titel die erste, also neueste', () {
    final ergebnis = vorlagenDistinct([
      a('3', 'Fegen'),
      a('2', 'Putzen'),
      a('1', 'Fegen'),
    ]);

    expect(ergebnis.map((v) => v.id), ['3', '2']);
  });

  test('vorlagenDistinct vergleicht Titel ohne Groß-/Kleinschreibung', () {
    final ergebnis = vorlagenDistinct([a('2', 'fegen'), a('1', 'FEGEN')]);

    expect(ergebnis.map((v) => v.id), ['2']);
  });

  test('vorlagenDistinct mit leerer Liste gibt leere Liste', () {
    expect(vorlagenDistinct([]), isEmpty);
  });

  test('escapeIlike maskiert Prozent und Unterstrich', () {
    expect(escapeIlike('50%_fertig'), r'50\%\_fertig');
  });

  test('escapeIlike lässt normalen Text unverändert', () {
    expect(escapeIlike('Fegen Küche'), 'Fegen Küche');
  });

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

  // Supabase ist in Tests tabu; geprüft wird der Vertrag am Fake, den die
  // Features nutzen (select eq id, maybeSingle, auch gelöschte).
  test('nachId liefert auch gelöschte Aufgaben', () async {
    final weg = Aufgabe(
      id: 't2',
      householdId: 'a',
      emoji: '🧹',
      titel: 'Weg',
      art: Art.einmalig,
      geloescht: true,
    );
    final repo = FakeAufgabenRepository(aufgaben: [a('t1', 'Fegen'), weg]);

    expect((await repo.nachId('t2'))?.titel, 'Weg');
  });

  test('nachId mit unbekannter id liefert null', () async {
    final repo = FakeAufgabenRepository(aufgaben: [a('t1', 'Fegen')]);

    expect(await repo.nachId('nix'), isNull);
  });
}
