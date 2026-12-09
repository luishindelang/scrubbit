import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/einstellungen/einstellungen.dart';
import 'package:scrubbit/core/einstellungen/einstellungen_provider.dart';
import 'package:scrubbit/core/einstellungen/einstellungen_repository.dart';
import 'package:scrubbit/core/household/household_model.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/network/network.dart';

import '../household/fake_household_repository.dart';
import 'fake_einstellungen_repository.dart';

void main() {
  Future<ProviderContainer> load(
    FakeEinstellungenRepository repository, {
    Household? household = anna,
  }) async {
    final container = ProviderContainer.test(
      overrides: [
        currentHouseholdProvider.overrideWithValue(AsyncData(household)),
        einstellungenRepositoryProvider.overrideWithValue(repository),
      ],
    );
    container.listen(einstellungenProvider, (_, _) {});
    await container.read(einstellungenProvider.future);
    return container;
  }

  Einstellungen stand(ProviderContainer c) =>
      c.read(einstellungenProvider).requireValue;

  test('lädt die Einstellungen des aktuellen Haushalts', () async {
    final repository = FakeEinstellungenRepository(
      start: const Einstellungen(strafpunkte: false),
    );
    final container = await load(repository);

    expect(repository.geladen, ['a']);
    expect(stand(container), const Einstellungen(strafpunkte: false));
  });

  test('ohne Haushalt Standardwerte und kein Aufruf', () async {
    final repository = FakeEinstellungenRepository(
      start: const Einstellungen(strafpunkte: false),
    );
    final container = await load(repository, household: null);

    expect(stand(container), const Einstellungen());
    expect(repository.geladen, isEmpty);
  });

  test('setStrafpunkte ändert den State und speichert mit Haushalt', () async {
    final repository = FakeEinstellungenRepository();
    final container = await load(repository);

    await container.read(einstellungenProvider.notifier).setStrafpunkte(false);

    expect(stand(container), const Einstellungen(strafpunkte: false));
    expect(repository.gespeichert.single, (
      'a',
      const Einstellungen(strafpunkte: false),
    ));
  });

  test(
    'setVerpassteWichtig ändert den State und speichert mit Haushalt',
    () async {
      final repository = FakeEinstellungenRepository();
      final container = await load(repository);

      await container
          .read(einstellungenProvider.notifier)
          .setVerpassteWichtig(true);

      expect(stand(container), const Einstellungen(verpassteWichtig: true));
      expect(repository.gespeichert.single, (
        'a',
        const Einstellungen(verpassteWichtig: true),
      ));
    },
  );

  test('Speicherfehler stellt den alten Stand her und wirft', () async {
    final container = await load(
      FakeEinstellungenRepository(saveError: const NetworkException()),
    );

    await expectLater(
      container.read(einstellungenProvider.notifier).setStrafpunkte(false),
      throwsA(isA<AppException>()),
    );

    expect(stand(container), const Einstellungen());
  });
}
