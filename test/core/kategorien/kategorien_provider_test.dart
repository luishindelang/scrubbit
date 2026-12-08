import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/household/household_model.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/kategorien/kategorie.dart';
import 'package:scrubbit/core/kategorien/kategorien_provider.dart';
import 'package:scrubbit/core/kategorien/kategorien_repository.dart';
import 'package:scrubbit/core/network/network.dart';

import '../household/fake_household_repository.dart';
import 'fake_kategorien_repository.dart';

void main() {
  Future<ProviderContainer> load(
    FakeKategorienRepository repository, {
    Household? household = anna,
  }) async {
    final container = ProviderContainer.test(
      overrides: [
        currentHouseholdProvider.overrideWithValue(AsyncData(household)),
        kategorienRepositoryProvider.overrideWithValue(repository),
      ],
    );
    container.listen(kategorienProvider, (_, _) {});
    await container.read(kategorienProvider.future);
    return container;
  }

  List<String> namen(ProviderContainer container) => [
    for (final k in container.read(kategorienProvider).requireValue) k.name,
  ];

  test('lädt die Kategorien des aktuellen Haushalts nach Name', () async {
    final repository = FakeKategorienRepository();
    final container = await load(repository);

    expect(repository.listed, ['a']);
    expect(namen(container), ['Bad', 'Küche']);
  });

  test('ohne Haushalt leere Liste und kein Aufruf', () async {
    final repository = FakeKategorienRepository();
    final container = await load(repository, household: null);

    expect(namen(container), isEmpty);
    expect(repository.listed, isEmpty);
  });

  test('anlegen ruft das Repo und sortiert die neue ein', () async {
    final repository = FakeKategorienRepository();
    final container = await load(repository);

    await container.read(kategorienProvider.notifier).anlegen('🌿', 'Garten');
    await container.read(kategorienProvider.future);

    expect(repository.angelegt, [('a', '🌿', 'Garten')]);
    expect(namen(container), ['Bad', 'Garten', 'Küche']);
  });

  test('aendern ruft das Repo und sortiert neu', () async {
    final repository = FakeKategorienRepository();
    final container = await load(repository);
    const neu = Kategorie(id: 'k2', name: 'Zimmer', emoji: '🛏');

    await container.read(kategorienProvider.notifier).aendern(neu);
    await container.read(kategorienProvider.future);

    expect(repository.geaendert.single, same(neu));
    expect(namen(container), ['Küche', 'Zimmer']);
  });

  for (final auchErledigte in [false, true]) {
    test('loeschen mit auchErledigte=$auchErledigte entfernt', () async {
      final repository = FakeKategorienRepository();
      final container = await load(repository);

      await container
          .read(kategorienProvider.notifier)
          .loeschen('k2', auchErledigte: auchErledigte);
      await container.read(kategorienProvider.future);

      expect(repository.geloescht, [('k2', auchErledigte)]);
      expect(namen(container), ['Küche']);
    });
  }

  for (final (aktion, run)
      in <(String, Future<void> Function(KategorienNotifier))>[
        ('anlegen', (n) => n.anlegen('🌿', 'Garten')),
        (
          'aendern',
          (n) => n.aendern(const Kategorie(id: 'k2', name: 'Z', emoji: '🛁')),
        ),
        ('loeschen', (n) => n.loeschen('k2', auchErledigte: false)),
      ]) {
    test('Fehler bei $aktion wird geworfen, Liste bleibt', () async {
      final container = await load(
        FakeKategorienRepository(writeError: const NetworkException()),
      );

      await expectLater(
        run(container.read(kategorienProvider.notifier)),
        throwsA(isA<NetworkException>()),
      );

      expect(namen(container), ['Bad', 'Küche']);
    });
  }
}
