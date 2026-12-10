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

  Map<String, dynamic> zeile(String id, String art) => {
    'id': id,
    'art': art,
    'aufgabe_id': null,
    'text': 'x',
    'am': '2025-07-23T08:00:00Z',
    'gelesen': false,
    'tasks': null,
  };

  test('neuigkeitenAusJson behält die 4 Glocken-Arten in Reihenfolge', () {
    final r = neuigkeitenAusJson([
      for (final (i, a) in NeuigkeitArt.values.indexed) zeile('n$i', a.db),
    ]);
    expect([for (final n in r) n.art], NeuigkeitArt.values);
    expect([for (final n in r) n.id], ['n0', 'n1', 'n2', 'n3']);
  });

  test('neuigkeitenAusJson überspringt verpasst und steht_an', () {
    final r = neuigkeitenAusJson([
      zeile('a', 'verpasst'),
      zeile('b', 'geaendert'),
      zeile('c', 'steht_an'),
    ]);
    expect([for (final n in r) n.id], ['b']);
  });

  test('neuigkeitenAusJson stürzt bei unbekannter art nicht ab', () {
    expect(neuigkeitenAusJson([zeile('a', 'xyz')]), isEmpty);
  });

  test('neuigkeitenAusJson mit leerer Liste ist leer', () {
    expect(neuigkeitenAusJson([]), isEmpty);
  });

  test('jede Art kennt ihren DB-Wert', () {
    expect(
      [for (final a in NeuigkeitArt.values) a.db],
      ['jetzt_wichtig', 'geaendert', 'neue_notiz', 'nicht_mitgemacht'],
    );
  });
}
