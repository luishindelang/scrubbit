import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_provider.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_repository.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/core/punkte/punkte_repository.dart';
import 'package:scrubbit/features/aufgaben/application/aufgabe_abhaken_controller.dart';

import '../../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../../core/erledigungen/fake_erledigungen_repository.dart';
import '../../../core/household/fake_household_repository.dart';
import '../../../core/punkte/fake_punkte_repository.dart';

void main() {
  const aufgabe = Aufgabe(
    id: 't1',
    householdId: 'a',
    emoji: '🧹',
    titel: 'Fegen',
    art: Art.einmalig,
  );

  ProviderContainer container(FakeErledigungenRepository repo) {
    final c = ProviderContainer.test(
      overrides: [
        currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
        erledigungenRepositoryProvider.overrideWithValue(repo),
        aufgabenRepositoryProvider.overrideWithValue(FakeAufgabenRepository()),
        punkteRepositoryProvider.overrideWithValue(FakePunkteRepository()),
      ],
    );
    c.listen(aufgabeAbhakenControllerProvider, (_, _) {});
    c.listen(erledigungenProvider, (_, _) {});
    return c;
  }

  Future<bool> abhaken(ProviderContainer c) => c
      .read(aufgabeAbhakenControllerProvider.notifier)
      .abhaken(
        aufgabe: aufgabe,
        wer: const ['u1'],
        punkte: 1,
        erledigtAm: DateTime.utc(2025, 7, 23, 8),
        geplant: DateTimeRange(
          start: DateTime(2025, 7, 23),
          end: DateTime(2025, 7, 23),
        ),
      );

  test('abhaken lädt erledigungenProvider neu', () async {
    final repo = FakeErledigungenRepository();
    final c = container(repo);
    await c.read(erledigungenProvider.future);
    expect(repo.listed, ['a']);

    await abhaken(c);
    await c.read(erledigungenProvider.future);

    expect(repo.listed, ['a', 'a']);
  });

  test('abhaken mit Fehler lädt erledigungenProvider nicht neu', () async {
    final repo = FakeErledigungenRepository(
      error: const NetworkException('Kaputt'),
    );
    final c = container(repo);
    await expectLater(
      c.read(erledigungenProvider.future),
      throwsA(isA<AppException>()),
    );
    expect(repo.listed, ['a']);

    await abhaken(c);
    await expectLater(
      c.read(erledigungenProvider.future),
      throwsA(isA<AppException>()),
    );

    expect(repo.listed, ['a']);
  });
}
