import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/household/household_model.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/features/aufgaben/application/vorlagen_provider.dart';

import '../../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../../core/household/fake_household_repository.dart';

void main() {
  const treffer = Aufgabe(
    id: 'v1',
    householdId: 'a',
    emoji: '🧹',
    titel: 'Fegen',
    art: Art.einmalig,
  );

  Future<List<Aufgabe>> lade(
    FakeAufgabenRepository repository,
    String suche, {
    Household? household = anna,
  }) {
    final container = ProviderContainer.test(
      overrides: [
        currentHouseholdProvider.overrideWithValue(AsyncData(household)),
        aufgabenRepositoryProvider.overrideWithValue(repository),
      ],
    );
    container.listen(vorlagenProvider(suche), (_, _) {});
    return container.read(vorlagenProvider(suche).future);
  }

  test('zwei Zeichen fragen das Repository mit Haushalt und Suche', () async {
    final repository = FakeAufgabenRepository(vorlagenListe: [treffer]);

    final liste = await lade(repository, 'Fe');

    expect(liste, [treffer]);
    expect(repository.vorlagenAufrufe, [('a', 'Fe')]);
  });

  test('ein Zeichen gibt leer ohne Repository-Aufruf', () async {
    final repository = FakeAufgabenRepository(vorlagenListe: [treffer]);

    expect(await lade(repository, 'F'), isEmpty);
    expect(repository.vorlagenAufrufe, isEmpty);
  });

  test('Leerraum zählt für die Schwelle nicht mit', () async {
    final repository = FakeAufgabenRepository(vorlagenListe: [treffer]);

    expect(await lade(repository, ' F '), isEmpty);
    expect(repository.vorlagenAufrufe, isEmpty);
  });

  test('ohne Haushalt leer ohne Repository-Aufruf', () async {
    final repository = FakeAufgabenRepository(vorlagenListe: [treffer]);

    expect(await lade(repository, 'Fe', household: null), isEmpty);
    expect(repository.vorlagenAufrufe, isEmpty);
  });
}
