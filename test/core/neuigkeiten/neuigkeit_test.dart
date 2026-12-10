import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/neuigkeiten/neuigkeit.dart';

void main() {
  test('fromJson liest Zeile samt Aufgabe und lokaler Zeit', () {
    final n = Neuigkeit.fromJson({
      'id': 'n1',
      'art': 'neue_notiz',
      'aufgabe_id': 't1',
      'text': 'Hallo',
      'am': '2025-07-23T08:00:00Z',
      'gelesen': false,
      'tasks': {'titel': 'Fegen', 'emoji': '🧹'},
    });
    expect(n.art, NeuigkeitArt.neueNotiz);
    expect(n.titel, 'Fegen');
    expect(n.emoji, '🧹');
    expect(n.am, DateTime.utc(2025, 7, 23, 8).toLocal());
  });

  test('fromJson ohne Aufgabe lässt Titel leer', () {
    final n = Neuigkeit.fromJson({
      'id': 'n1',
      'art': 'nicht_mitgemacht',
      'aufgabe_id': null,
      'text': 'x',
      'am': '2025-07-23T08:00:00Z',
      'gelesen': true,
      'tasks': null,
    });
    expect(n.art, NeuigkeitArt.nichtMitgemacht);
    expect(n.titel, isNull);
    expect(n.gelesen, isTrue);
  });

  test('jede Art kennt ihren DB-Wert', () {
    expect(
      [for (final a in NeuigkeitArt.values) a.db],
      ['jetzt_wichtig', 'geaendert', 'neue_notiz', 'nicht_mitgemacht'],
    );
  });
}
