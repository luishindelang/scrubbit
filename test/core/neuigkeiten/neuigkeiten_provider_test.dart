import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/core/neuigkeiten/neuigkeit.dart';
import 'package:scrubbit/core/neuigkeiten/neuigkeiten_provider.dart';
import 'package:scrubbit/core/neuigkeiten/neuigkeiten_repository.dart';

import '../household/fake_household_repository.dart';
import 'fake_neuigkeiten_repository.dart';

void main() {
  Future<ProviderContainer> load(FakeNeuigkeitenRepository repo) async {
    final c = ProviderContainer.test(
      overrides: [
        currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
        neuigkeitenRepositoryProvider.overrideWithValue(repo),
      ],
    );
    c
      ..listen(neuigkeitenProvider, (_, _) {})
      ..listen(ungeleseneProvider, (_, _) {});
    await c.read(neuigkeitenProvider.future);
    return c;
  }

  test('ungeleseneProvider zählt nur Ungelesene', () async {
    final c = await load(
      FakeNeuigkeitenRepository(
        liste: [neuigkeit('1'), neuigkeit('2', gelesen: true), neuigkeit('3')],
      ),
    );
    expect(c.read(ungeleseneProvider), 2);
  });

  test('anlegen schreibt mit Haushalt und lädt neu', () async {
    final repo = FakeNeuigkeitenRepository();
    final c = await load(repo);
    await c
        .read(neuigkeitenProvider.notifier)
        .anlegen(
          art: NeuigkeitArt.nichtMitgemacht,
          aufgabeId: 't1',
          text: 'Victor hat nicht mitgemacht',
        );
    expect(repo.angelegt, [
      ('a', NeuigkeitArt.nichtMitgemacht, 't1', 'Victor hat nicht mitgemacht'),
    ]);
  });

  test('gelesen und alleGelesen rufen das Repository', () async {
    final repo = FakeNeuigkeitenRepository(liste: [neuigkeit('1')]);
    final c = await load(repo);
    await c.read(neuigkeitenProvider.notifier).gelesen('1');
    await c.read(neuigkeitenProvider.notifier).alleGelesen();
    expect(repo.gelesenIds, ['1']);
    expect(repo.alleGelesenAufrufe, 1);
  });

  test('melden legt alle an und schluckt Fehler', () async {
    final repo = FakeNeuigkeitenRepository();
    final c = await load(repo);
    await c.read(neuigkeitenProvider.notifier).melden('t1', [
      (art: NeuigkeitArt.geaendert, text: 'a', empfaenger: null),
      (art: NeuigkeitArt.neueNotiz, text: 'b', empfaenger: null),
    ]);
    expect(repo.angelegt.length, 2);

    final kaputt = await load(
      FakeNeuigkeitenRepository(error: const NetworkException('weg')),
    );
    await kaputt.read(neuigkeitenProvider.notifier).melden('t1', [
      (art: NeuigkeitArt.geaendert, text: 'a', empfaenger: null),
    ]);
  });

  test('melden speichert den Empfänger je Entwurf', () async {
    final repo = FakeNeuigkeitenRepository();
    final c = await load(repo);
    await c.read(neuigkeitenProvider.notifier).melden('t1', [
      (art: NeuigkeitArt.geaendert, text: 'a', empfaenger: ['u1', 'u2']),
      (art: NeuigkeitArt.neueNotiz, text: 'b', empfaenger: null),
    ]);
    expect(repo.empfaenger, [
      ['u1', 'u2'],
      null,
    ]);
  });

  test('anlegen ohne empfaenger gibt null ans Repository', () async {
    final repo = FakeNeuigkeitenRepository();
    final c = await load(repo);
    await c
        .read(neuigkeitenProvider.notifier)
        .anlegen(art: NeuigkeitArt.geaendert, aufgabeId: 't1', text: 'x');
    expect(repo.empfaenger, [null]);
  });

  test('anlegen mit empfaenger gibt die Liste ans Repository', () async {
    final repo = FakeNeuigkeitenRepository();
    final c = await load(repo);
    await c
        .read(neuigkeitenProvider.notifier)
        .anlegen(
          art: NeuigkeitArt.geaendert,
          aufgabeId: 't1',
          text: 'x',
          empfaenger: ['u1'],
        );
    expect(repo.empfaenger, [
      ['u1'],
    ]);
  });
}
