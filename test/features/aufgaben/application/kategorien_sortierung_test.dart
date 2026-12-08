import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/kategorien/kategorie.dart';
import 'package:scrubbit/features/aufgaben/application/kategorien_sortierung.dart';

import '../../../core/kategorien/fake_kategorien_repository.dart';

void main() {
  test('nachHaeufigkeit: häufigste zuerst, Gleichstand alphabetisch', () {
    const garten = Kategorie(id: 'k3', name: 'Garten', emoji: '🌱');

    final sortiert = nachHaeufigkeit([kueche, garten, bad], {'k3': 4});

    expect(sortiert.map((k) => k.name), ['Garten', 'Bad', 'Küche']);
  });
}
