import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/punkte/punkte_verlauf.dart';

void main() {
  final jetzt = DateTime.utc(2026, 7, 23, 12);
  DateTime vor(int tage) => jetzt.subtract(Duration(days: tage));

  test('buchungenAus: Erledigung zählt für jede Person in wer voll', () {
    final b = buchungenAus(
      erledigungen: [
        {
          'wer': ['a', 'b'],
          'punkte': 3,
          'erledigt_am': vor(1).toIso8601String(),
        },
      ],
      einloesungen: const [],
      strafen: const [],
    );

    expect(b.map((x) => (x.userId, x.delta)), [('a', 3), ('b', 3)]);
  });

  test('buchungenAus: Gutschein und Strafpunkt ziehen ab', () {
    final b = buchungenAus(
      erledigungen: const [],
      einloesungen: [
        {'user_id': 'a', 'kosten': 15, 'am': vor(2).toIso8601String()},
      ],
      strafen: [
        {'user_id': 'b', 'punkte': 2, 'am': vor(3).toIso8601String()},
      ],
    );

    expect(b.map((x) => (x.userId, x.delta)), [('a', -15), ('b', -2)]);
  });

  test('stufenReihe: Stufen hoch und runter, endet im Endstand', () {
    final b = [
      Buchung('a', vor(5), 4),
      Buchung('a', vor(3), -3),
      Buchung('b', vor(4), 9),
    ];

    final r = stufenReihe(b, 'a', 10, vor(7), jetzt);

    // Start 10 - (4 - 3) = 9, dann senkrechte Stufen, dann Endstand.
    expect(r.map((p) => p.wert), [9, 9, 13, 13, 10, 10]);
    expect(r.first.t, vor(7));
    expect(r.last.t, jetzt);
  });

  test('stufenReihe: Buchung vor dem Fenster ändert nur den Startwert', () {
    final r = stufenReihe([Buchung('a', vor(20), 5)], 'a', 5, vor(7), jetzt);

    expect(r.map((p) => p.wert), [5, 5]);
  });

  test('stufenReihe: Person ohne Buchung und ohne Stand ist flach bei 0', () {
    final r = stufenReihe(const [], 'x', 0, vor(7), jetzt);

    expect(r.map((p) => p.wert), [0, 0]);
  });

  test('fensterStart: Woche 7 Tage, Monat 30 Tage', () {
    expect(fensterStart(const [], PunkteZeitraum.woche, jetzt), vor(7));
    expect(fensterStart(const [], PunkteZeitraum.monat, jetzt), vor(30));
  });

  test('fensterStart: Gesamt beginnt bei der ersten Buchung', () {
    final b = [Buchung('a', vor(40), 1), Buchung('b', vor(90), 1)];

    expect(fensterStart(b, PunkteZeitraum.gesamt, jetzt), vor(90));
    expect(fensterStart(const [], PunkteZeitraum.gesamt, jetzt), vor(7));
  });
}
