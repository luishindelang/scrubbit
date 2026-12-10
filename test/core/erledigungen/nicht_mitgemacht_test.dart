import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/erledigungen/nicht_mitgemacht.dart';

Aufgabe _a(WerModus modus) => Aufgabe(
  householdId: 'h',
  emoji: '🧹',
  titel: 'Bad',
  art: Art.einmalig,
  nutzer: const ['a', 'b', 'c'],
  werModus: modus,
);

void main() {
  test('UND, nur a macht mit: b und c in Reihenfolge', () {
    expect(nichtMitgemacht(_a(WerModus.alle), ['a']), ['b', 'c']);
  });

  test('UND, alle machen mit: niemand', () {
    expect(nichtMitgemacht(_a(WerModus.alle), ['c', 'b', 'a']), isEmpty);
  });

  test('UND, Fremder in wer wird ignoriert', () {
    expect(nichtMitgemacht(_a(WerModus.alle), ['x', 'a', 'b']), ['c']);
  });

  test('einer: nie Nicht-Mitmacher', () {
    expect(nichtMitgemacht(_a(WerModus.einer), ['a']), isEmpty);
  });
}
