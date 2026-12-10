import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/household/household_model.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/features/uebersicht/application/statistik_provider.dart';
import 'package:scrubbit/features/uebersicht/data/statistik_repository.dart';
import 'package:scrubbit/features/uebersicht/domain/statistik.dart';

import '../../../core/household/fake_household_repository.dart';
import 'fake_statistik_repository.dart';

void main() {
  ProviderContainer build(
    FakeStatistikRepository repo, {
    AsyncValue<Household?> haushalt = const AsyncData(anna),
  }) {
    final c = ProviderContainer.test(
      overrides: [
        currentHouseholdProvider.overrideWithValue(haushalt),
        statistikRepositoryProvider.overrideWithValue(repo),
      ],
    );
    c.listen(statistikProvider, (_, _) {});
    return c;
  }

  test('statistikProvider liefert die Rohdaten des Repositories', () async {
    final daten = StatistikRohdaten(
      erledigungen: const [],
      missed: [
        {'id': 'm1'},
      ],
      strafen: const [],
      verschiebungen: const [],
    );
    final repo = FakeStatistikRepository(daten: daten);
    final c = build(repo);

    final ergebnis = await c.read(statistikProvider.future);

    expect(ergebnis, same(daten));
    expect(repo.geladen, ['a']);
  });

  test('statistikProvider: Fehler wird AsyncError', () async {
    const fehler = NetworkException('Kaputt');
    final c = build(FakeStatistikRepository(error: fehler));

    await expectLater(c.read(statistikProvider.future), throwsA(fehler));
    expect(c.read(statistikProvider).error, fehler);
  });

  test('statistikProvider ohne Haushalt liefert leere Rohdaten', () async {
    final repo = FakeStatistikRepository(error: 'nie aufgerufen');
    final c = build(repo, haushalt: const AsyncData(null));

    final ergebnis = await c.read(statistikProvider.future);

    expect(ergebnis.missed, isEmpty);
    expect(ergebnis.erledigungen, isEmpty);
    expect(repo.geladen, isEmpty);
  });
}
