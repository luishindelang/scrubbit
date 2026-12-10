import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/gutscheine/gutschein.dart';
import 'package:scrubbit/features/gutscheine/domain/gutscheine_verlauf.dart';

Einloesung e(String id, String user, int tag, {String? emoji = '☕'}) =>
    Einloesung(
      id: id,
      userId: user,
      am: DateTime(2026, 12, tag),
      kosten: 10,
      gutscheinId: emoji == null ? null : 'g$emoji',
      titel: emoji == null ? null : 'T',
      emoji: emoji,
    );

void main() {
  test('je Person gruppiert, neueste zuerst', () {
    final je = einloesungenJePerson([
      e('a', 'u1', 1),
      e('b', 'u2', 2),
      e('c', 'u1', 3),
    ]);
    expect([for (final x in je['u1']!) x.id], ['c', 'a']);
    expect([for (final x in je['u2']!) x.id], ['b']);
  });

  test('beliebteste: nach Anzahl, höchstens max, gelöschte zählen nicht', () {
    final liste = [
      e('1', 'u1', 1),
      e('2', 'u1', 2),
      e('3', 'u1', 3, emoji: '🎮'),
      e('4', 'u1', 4, emoji: '🍦'),
      e('5', 'u1', 5, emoji: null),
    ];
    expect(beliebteste(liste, max: 2), [
      (emoji: '☕', anzahl: 2),
      (emoji: '🎮', anzahl: 1),
    ]);
    expect(beliebteste(liste).length, 3);
  });
}
