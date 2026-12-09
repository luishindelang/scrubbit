import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/core/punkte/punkte_provider.dart';
import 'package:scrubbit/core/punkte/punkte_repository.dart';
import 'package:scrubbit/core/punkte/punkte_verlauf.dart';

import '../household/fake_household_repository.dart';
import 'fake_punkte_repository.dart';

void main() {
  ProviderContainer build(
    FakePunkteRepository repository, {
    bool haushalt = true,
  }) {
    final c = ProviderContainer.test(
      overrides: [
        currentHouseholdProvider.overrideWithValue(
          AsyncData(haushalt ? anna : null),
        ),
        punkteRepositoryProvider.overrideWithValue(repository),
      ],
    );
    c.listen(punktestandProvider, (_, _) {});
    return c;
  }

  test('punktestandProvider lädt den Stand des aktuellen Haushalts', () async {
    final repository = FakePunkteRepository(punkte: {'u1': 36, 'u2': 12});
    final c = build(repository);

    final stand = await c.read(punktestandProvider.future);

    expect(repository.abgefragt, ['a']);
    expect(stand, {'u1': 36, 'u2': 12});
  });

  test('punktestandProvider: fehlende Person liest sich als 0', () async {
    final c = build(FakePunkteRepository(punkte: {'u1': 5}));

    final stand = await c.read(punktestandProvider.future);

    expect(stand['u1'] ?? 0, 5);
    expect(stand['u3'] ?? 0, 0);
  });

  test('punktestandProvider ohne Haushalt ist leer ohne Aufruf', () async {
    final repository = FakePunkteRepository(punkte: {'u1': 5});
    final c = build(repository, haushalt: false);

    expect(await c.read(punktestandProvider.future), isEmpty);
    expect(repository.abgefragt, isEmpty);
  });

  test('punktestandProvider: Fehler wird AsyncError', () async {
    const fehler = NetworkException('Kaputt');
    final c = build(FakePunkteRepository(error: fehler));

    await expectLater(
      c.read(punktestandProvider.future),
      throwsA(isA<NetworkException>()),
    );
    expect(c.read(punktestandProvider).error, fehler);
  });

  test(
    'buchungenProvider lädt die Buchungen des aktuellen Haushalts',
    () async {
      final b = Buchung('u1', DateTime.utc(2026, 7, 1), 3);
      final repository = FakePunkteRepository(verlauf: [b]);
      final c = build(repository);
      c.listen(buchungenProvider, (_, _) {});

      expect(await c.read(buchungenProvider.future), [b]);
      expect(repository.abgefragt, contains('a'));
    },
  );

  test('buchungenProvider ohne Haushalt ist leer ohne Aufruf', () async {
    final repository = FakePunkteRepository();
    final c = build(repository, haushalt: false);
    c.listen(buchungenProvider, (_, _) {});

    expect(await c.read(buchungenProvider.future), isEmpty);
    expect(repository.abgefragt, isEmpty);
  });
}
