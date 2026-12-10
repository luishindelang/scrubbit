import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/gutscheine/gutscheine_provider.dart';
import 'package:scrubbit/core/gutscheine/gutscheine_repository.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/core/punkte/punkte_provider.dart';
import 'package:scrubbit/core/punkte/punkte_repository.dart';

import '../household/fake_household_repository.dart';
import '../nutzer/fake_members_repository.dart';
import '../punkte/fake_punkte_repository.dart';
import 'fake_gutscheine_repository.dart';

void main() {
  Future<ProviderContainer> load(
    FakeGutscheineRepository repo, {
    FakePunkteRepository? punkte,
  }) async {
    final container = ProviderContainer.test(
      overrides: [
        currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
        gutscheineRepositoryProvider.overrideWithValue(repo),
        punkteRepositoryProvider.overrideWithValue(
          punkte ?? FakePunkteRepository(),
        ),
      ],
    );
    container
      ..listen(gutscheineProvider, (_, _) {})
      ..listen(einloesungenProvider, (_, _) {})
      ..listen(punktestandProvider, (_, _) {})
      ..listen(buchungenProvider, (_, _) {});
    await container.read(gutscheineProvider.future);
    await container.read(einloesungenProvider.future);
    return container;
  }

  List<String> titel(ProviderContainer c) => [
    for (final g in c.read(gutscheineProvider).requireValue) g.titel,
  ];

  test('lädt die Gutscheine des Haushalts', () async {
    final c = await load(FakeGutscheineRepository());
    expect(titel(c), ['Kaffee', 'Zocken']);
  });

  test('anlegen schreibt mit Haushalt und lädt neu', () async {
    final repo = FakeGutscheineRepository();
    final c = await load(repo);
    await c
        .read(gutscheineProvider.notifier)
        .anlegen(emoji: '🍦', titel: 'Eis', kosten: 18, farbe: 'f6d9df');
    await c.read(gutscheineProvider.future);
    expect(repo.angelegt, [('a', '🍦', 'Eis', 18, 'f6d9df')]);
    expect(titel(c), ['Kaffee', 'Zocken', 'Eis']);
  });

  test('aendern und loeschen rufen das Repo und laden neu', () async {
    final repo = FakeGutscheineRepository();
    final c = await load(repo);
    await c
        .read(gutscheineProvider.notifier)
        .aendern(kaffee.copyWith(titel: 'Latte'));
    await c.read(gutscheineProvider.notifier).loeschen('g2');
    await c.read(gutscheineProvider.future);
    expect(repo.geaendert.single.titel, 'Latte');
    expect(repo.geloescht, ['g2']);
    expect(titel(c), ['Latte']);
  });

  test(
    'einloesen schreibt und lädt Einlösungen, Stand, Buchungen neu',
    () async {
      final repo = FakeGutscheineRepository();
      final punkte = FakePunkteRepository(punkte: {'u1': 20});
      final c = await load(repo, punkte: punkte);
      await c.read(punktestandProvider.future);
      await c.read(buchungenProvider.future);
      final vorher = punkte.abgefragt.length;

      await c.read(einloesungenProvider.notifier).einloesen(kaffee, alex);
      await c.read(einloesungenProvider.future);
      await c.read(punktestandProvider.future);
      await c.read(buchungenProvider.future);

      expect(repo.eingeloest, [('a', 'g1', 'u1')]);
      expect(c.read(einloesungenProvider).requireValue.single.titel, 'Kaffee');
      // Prüfung (1) plus Neuladen von Stand und Buchungen (2).
      expect(punkte.abgefragt.length - vorher, 3);
    },
  );

  test('einloesen mit zu wenig Punkten wirft und schreibt nichts', () async {
    final repo = FakeGutscheineRepository();
    final c = await load(
      repo,
      punkte: FakePunkteRepository(punkte: {'u1': 14}),
    );
    await expectLater(
      c.read(einloesungenProvider.notifier).einloesen(kaffee, alex),
      throwsA(
        isA<ValidationException>().having(
          (e) => e.message,
          'message',
          'zu_wenig_punkte',
        ),
      ),
    );
    expect(repo.eingeloest, isEmpty);
  });

  test('Person ohne Punkte-Zeile zählt als 0', () async {
    final repo = FakeGutscheineRepository();
    final c = await load(repo);
    await expectLater(
      c.read(einloesungenProvider.notifier).einloesen(kaffee, bea),
      throwsA(isA<ValidationException>()),
    );
    expect(repo.eingeloest, isEmpty);
  });
}
