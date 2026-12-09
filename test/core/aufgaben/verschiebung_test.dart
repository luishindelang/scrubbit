import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/verschiebung.dart';

void main() {
  final v = Verschiebung(
    householdId: 'a',
    aufgabeId: 't1',
    von: DateTime(2025, 7, 23),
    auf: DateTime(2025, 7, 25),
  );

  test('toJson schreibt nur Datum ohne Zeit', () {
    expect(v.toJson()['von'], '2025-07-23');
    expect(v.toJson()['auf'], '2025-07-25');
  });

  test('toJson enthält kein wer und keine id', () {
    expect(v.toJson(), {
      'household_id': 'a',
      'aufgabe_id': 't1',
      'von': '2025-07-23',
      'auf': '2025-07-25',
    });
  });

  test('fromJson liest die Datumsfelder als Tage', () {
    final g = Verschiebung.fromJson({
      'household_id': 'a',
      'aufgabe_id': 't1',
      'von': '2025-07-23',
      'auf': '2025-07-25',
    });

    expect(g.householdId, 'a');
    expect(g.aufgabeId, 't1');
    expect(g.von, DateTime(2025, 7, 23));
    expect(g.auf, DateTime(2025, 7, 25));
  });
}
