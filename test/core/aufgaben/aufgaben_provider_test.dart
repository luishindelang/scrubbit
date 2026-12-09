import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_provider.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/network/network.dart';

import '../household/fake_household_repository.dart';
import 'fake_aufgaben_repository.dart';

void main() {
  const fegen = Aufgabe(
    householdId: 'a',
    emoji: '🧹',
    titel: 'Fegen',
    art: Art.einmalig,
  );
  const fremd = Aufgabe(
    householdId: 'b',
    emoji: '🍳',
    titel: 'Kochen',
    art: Art.einmalig,
  );

  ProviderContainer build(
    FakeAufgabenRepository repository, {
    bool haushalt = true,
  }) {
    final c = ProviderContainer.test(
      overrides: [
        currentHouseholdProvider.overrideWithValue(
          AsyncData(haushalt ? anna : null),
        ),
        aufgabenRepositoryProvider.overrideWithValue(repository),
      ],
    );
    c.listen(aufgabenProvider, (_, _) {});
    return c;
  }

  test('aufgabenProvider lädt nur die Aufgaben des Haushalts', () async {
    final repository = FakeAufgabenRepository(aufgaben: [fegen, fremd]);
    final c = build(repository);

    final liste = await c.read(aufgabenProvider.future);

    expect(repository.listed, ['a']);
    expect(liste, [fegen]);
  });

  test('aufgabenProvider ohne Haushalt ist leer ohne Aufruf', () async {
    final repository = FakeAufgabenRepository(aufgaben: [fegen]);
    final c = build(repository, haushalt: false);

    expect(await c.read(aufgabenProvider.future), isEmpty);
    expect(repository.listed, isEmpty);
  });

  test('aufgabenProvider: Fehler wird AsyncError', () async {
    const fehler = NetworkException('Kaputt');
    final c = build(FakeAufgabenRepository(listError: fehler));

    await expectLater(
      c.read(aufgabenProvider.future),
      throwsA(isA<NetworkException>()),
    );
    expect(c.read(aufgabenProvider).error, fehler);
  });

  test('invalidate lädt die Aufgaben neu', () async {
    final repository = FakeAufgabenRepository(aufgaben: [fegen]);
    final c = build(repository);
    await c.read(aufgabenProvider.future);

    c.invalidate(aufgabenProvider);
    await c.read(aufgabenProvider.future);

    expect(repository.listed, ['a', 'a']);
  });
}
