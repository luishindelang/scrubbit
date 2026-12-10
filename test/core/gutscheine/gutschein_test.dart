import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/gutscheine/gutschein.dart';

void main() {
  test('Gutschein.fromJson liest die Spalten', () {
    final g = Gutschein.fromJson({
      'id': 'g1',
      'emoji': '☕',
      'titel': 'Kaffee',
      'kosten': 15,
      'farbe': 'f6e0c9',
    });
    expect(
      (g.id, g.emoji, g.titel, g.kosten, g.farbe),
      ('g1', '☕', 'Kaffee', 15, 'f6e0c9'),
    );
  });

  test('copyWith ändert nur die genannten Felder', () {
    const g = Gutschein(
      id: 'g1',
      emoji: '☕',
      titel: 'Kaffee',
      kosten: 15,
      farbe: 'f6e0c9',
    );
    final neu = g.copyWith(kosten: 20);
    expect((neu.id, neu.titel, neu.kosten), ('g1', 'Kaffee', 20));
  });

  group('Einloesung.fromJson', () {
    final zeile = {
      'id': 'e1',
      'user_id': 'u1',
      'gutschein_id': 'g1',
      'am': '2026-12-01T10:00:00Z',
      'kosten': 15,
    };

    test('mit eingebettetem Gutschein', () {
      final e = Einloesung.fromJson({
        ...zeile,
        'vouchers': {'titel': 'Kaffee', 'emoji': '☕'},
      });
      expect((e.userId, e.kosten, e.titel, e.emoji), ('u1', 15, 'Kaffee', '☕'));
      expect(e.am.toUtc(), DateTime.utc(2026, 12, 1, 10));
    });

    test('ohne Gutschein (hart gelöscht) bleiben Titel und Emoji null', () {
      final e = Einloesung.fromJson({
        ...zeile,
        'gutschein_id': null,
        'vouchers': null,
      });
      expect((e.gutscheinId, e.titel, e.emoji), (null, null, null));
    });
  });
}
