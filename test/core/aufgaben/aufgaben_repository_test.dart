import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';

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
}
