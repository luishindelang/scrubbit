import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/erledigungen/erledigung.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_provider.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_repository.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/network/network.dart';

import '../household/fake_household_repository.dart';
import 'fake_erledigungen_repository.dart';

void main() {
  final erledigung = Erledigung(
    householdId: 'a',
    aufgabeId: 't1',
    wer: const ['u1'],
    erledigtAm: DateTime.utc(2025, 7, 23, 8),
    punkte: 1,
  );

  ProviderContainer build(
    FakeErledigungenRepository repo, {
    bool haushalt = true,
  }) {
    final c = ProviderContainer.test(
      overrides: [
        currentHouseholdProvider.overrideWithValue(
          AsyncData(haushalt ? anna : null),
        ),
        erledigungenRepositoryProvider.overrideWithValue(repo),
      ],
    );
    c.listen(erledigungenProvider, (_, _) {});
    return c;
  }

  test('erledigungenProvider lädt die Liste des Haushalts', () async {
    final repo = FakeErledigungenRepository(vorhanden: [erledigung]);
    final c = build(repo);

    final liste = await c.read(erledigungenProvider.future);

    expect(repo.listed, ['a']);
    expect(liste, [erledigung]);
  });

  test('erledigungenProvider ohne Haushalt ist leer ohne Aufruf', () async {
    final repo = FakeErledigungenRepository(vorhanden: [erledigung]);
    final c = build(repo, haushalt: false);

    expect(await c.read(erledigungenProvider.future), isEmpty);
    expect(repo.listed, isEmpty);
  });

  test('erledigungenProvider: Fehler wird AsyncError', () async {
    const fehler = NetworkException('Kaputt');
    final c = build(FakeErledigungenRepository(error: fehler));

    await expectLater(c.read(erledigungenProvider.future), throwsA(fehler));
    expect(c.read(erledigungenProvider).error, fehler);
  });
}
