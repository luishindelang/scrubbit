import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/erledigungen/nicht_mitgemacht.dart';

Aufgabe _a(WerModus modus, {List<String> nutzer = const ['a', 'b', 'c']}) =>
    Aufgabe(
      householdId: 'h',
      emoji: '🧹',
      titel: 'Bad',
      art: Art.einmalig,
      nutzer: nutzer,
      werModus: modus,
    );

void main() {
  test('UND, nur a macht mit: b und c in Reihenfolge', () {
    expect(nichtMitgemacht(_a(WerModus.alle), ['a'], const ['a', 'b', 'c']), [
      'b',
      'c',
    ]);
  });

  test('UND, alle machen mit: niemand', () {
    expect(
      nichtMitgemacht(
        _a(WerModus.alle),
        ['c', 'b', 'a'],
        const ['a', 'b', 'c'],
      ),
      isEmpty,
    );
  });

  test('UND, Fremder in wer wird ignoriert', () {
    expect(
      nichtMitgemacht(
        _a(WerModus.alle),
        ['x', 'a', 'b'],
        const ['a', 'b', 'c'],
      ),
      ['c'],
    );
  });

  test('einer: nie Nicht-Mitmacher', () {
    expect(
      nichtMitgemacht(_a(WerModus.einer), ['a'], const ['a', 'b', 'c']),
      isEmpty,
    );
  });

  test(
    'UND „für alle“ (nutzer leer): alle Mitglieder gelten als eingetragen',
    () {
      final a = _a(WerModus.alle, nutzer: const []);
      expect(nichtMitgemacht(a, ['b'], const ['a', 'b', 'c']), ['a', 'c']);
    },
  );
}
