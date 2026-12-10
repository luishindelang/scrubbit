import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/aufgaben/verschiebungen_provider.dart';
import 'package:scrubbit/core/aufgaben/verschiebungen_repository.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/core/neuigkeiten/neuigkeit.dart';
import 'package:scrubbit/core/neuigkeiten/neuigkeiten_repository.dart';
import 'package:scrubbit/features/aufgaben/application/aufgabe_verschieben_controller.dart';

import '../../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../../core/aufgaben/fake_verschiebungen_repository.dart';
import '../../../core/household/fake_household_repository.dart';
import '../../../core/neuigkeiten/fake_neuigkeiten_repository.dart';

void main() {
  const aufgabe = Aufgabe(
    id: 't1',
    householdId: 'a',
    emoji: '🧹',
    titel: 'Fegen',
    art: Art.einmalig,
  );
  final von = DateTime(2025, 7, 23);
  final auf = DateTime(2025, 7, 25);

  late FakeAufgabenRepository aufgabenRepo;

  ProviderContainer container(FakeVerschiebungenRepository repo) {
    aufgabenRepo = FakeAufgabenRepository();
    final c = ProviderContainer.test(
      overrides: [
        currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
        verschiebungenRepositoryProvider.overrideWithValue(repo),
        aufgabenRepositoryProvider.overrideWithValue(aufgabenRepo),
      ],
    );
    c.listen(aufgabeVerschiebenControllerProvider, (_, _) {});
    c.listen(verschiebungenProvider, (_, _) {});
    return c;
  }

  Future<bool> verschieben(ProviderContainer c) => c
      .read(aufgabeVerschiebenControllerProvider.notifier)
      .verschieben(aufgabe: aufgabe, von: von, auf: auf);

  test(
    'verschieben gibt die Verschiebung ans Repository und liefert true',
    () async {
      final repo = FakeVerschiebungenRepository();
      final c = container(repo);

      final ok = await verschieben(c);

      expect(ok, isTrue);
      final v = repo.verschoben.single;
      expect(v.householdId, 'a');
      expect(v.aufgabeId, 't1');
      expect(v.von, von);
      expect(v.auf, auf);
      expect(c.read(aufgabeVerschiebenControllerProvider).hasError, isFalse);
    },
  );

  test('verschieben lädt verschiebungenProvider neu', () async {
    final repo = FakeVerschiebungenRepository();
    final c = container(repo);
    await c.read(verschiebungenProvider.future);
    expect(repo.listed, ['a']);

    await verschieben(c);
    await c.read(verschiebungenProvider.future);

    expect(repo.listed, ['a', 'a']);
  });

  test('verschieben schreibt nie in die Aufgaben', () async {
    final c = container(FakeVerschiebungenRepository());

    await verschieben(c);

    expect(aufgabenRepo.geaendert, isEmpty);
    expect(aufgabenRepo.angelegt, isEmpty);
    expect(aufgabenRepo.geloescht, isEmpty);
  });

  test('verschieben mit Fehler setzt AsyncError und liefert false', () async {
    const fehler = NetworkException('Kaputt');
    final c = container(FakeVerschiebungenRepository(error: fehler));

    final ok = await verschieben(c);

    expect(ok, isFalse);
    expect(c.read(aufgabeVerschiebenControllerProvider).error, fehler);
  });

  test(
    'verschieben mit Fehler lädt verschiebungenProvider nicht neu',
    () async {
      final repo = FakeVerschiebungenRepository(
        error: const NetworkException('Kaputt'),
      );
      final c = container(repo);
      await c.read(verschiebungenProvider.future);

      await verschieben(c);
      await c.read(verschiebungenProvider.future);

      expect(repo.listed, ['a']);
    },
  );

  test('Verschieben legt die Neuigkeit an, bei Fehler nicht', () async {
    final news = FakeNeuigkeitenRepository();
    final c = ProviderContainer.test(
      overrides: [
        currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
        verschiebungenRepositoryProvider.overrideWithValue(
          FakeVerschiebungenRepository(),
        ),
        neuigkeitenRepositoryProvider.overrideWithValue(news),
      ],
    );
    c.listen(aufgabeVerschiebenControllerProvider, (_, _) {});
    const entwurf = (
      art: NeuigkeitArt.geaendert,
      text: 'Verschoben auf Fr',
      empfaenger: ['u1'],
    );

    await c
        .read(aufgabeVerschiebenControllerProvider.notifier)
        .verschieben(aufgabe: aufgabe, von: von, auf: auf, neuigkeit: entwurf);

    expect(news.angelegt, [
      ('a', NeuigkeitArt.geaendert, 't1', 'Verschoben auf Fr'),
    ]);
    expect(news.empfaenger, [
      ['u1'],
    ]);
  });
}
