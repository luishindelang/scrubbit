import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_provider.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/core/neuigkeiten/neuigkeit.dart';
import 'package:scrubbit/core/neuigkeiten/neuigkeiten_repository.dart';
import 'package:scrubbit/features/aufgaben/application/aufgabe_speichern_controller.dart';

import '../../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../../core/household/fake_household_repository.dart';
import '../../../core/neuigkeiten/fake_neuigkeiten_repository.dart';

void main() {
  const aufgabe = Aufgabe(
    householdId: 'a',
    emoji: '🧹',
    titel: 'Fegen',
    art: Art.einmalig,
  );

  ProviderContainer container(FakeAufgabenRepository repository) {
    final c = ProviderContainer(
      overrides: [aufgabenRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(c.dispose);
    c.listen(aufgabeSpeichernProvider, (_, _) {});
    return c;
  }

  test('speichern gibt die Aufgabe ans Repository und liefert true', () async {
    final repository = FakeAufgabenRepository();
    final c = container(repository);

    final ok = await c
        .read(aufgabeSpeichernProvider.notifier)
        .speichern(aufgabe);

    expect(ok, isTrue);
    expect(repository.angelegt, [aufgabe]);
    expect(c.read(aufgabeSpeichernProvider).hasError, isFalse);
  });

  test('speichern lädt aufgabenProvider neu', () async {
    final repository = FakeAufgabenRepository();
    final c = ProviderContainer.test(
      overrides: [
        currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
        aufgabenRepositoryProvider.overrideWithValue(repository),
      ],
    );
    c.listen(aufgabeSpeichernProvider, (_, _) {});
    c.listen(aufgabenProvider, (_, _) {});
    await c.read(aufgabenProvider.future);
    expect(repository.listed, ['a']);

    await c.read(aufgabeSpeichernProvider.notifier).speichern(aufgabe);
    await c.read(aufgabenProvider.future);

    expect(repository.listed, ['a', 'a']);
  });

  test('speichern mit Fehler lädt aufgabenProvider nicht neu', () async {
    final repository = FakeAufgabenRepository(
      error: const NetworkException('Kaputt'),
    );
    final c = ProviderContainer.test(
      overrides: [
        currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
        aufgabenRepositoryProvider.overrideWithValue(repository),
      ],
    );
    c.listen(aufgabeSpeichernProvider, (_, _) {});
    c.listen(aufgabenProvider, (_, _) {});
    await c.read(aufgabenProvider.future);

    await c.read(aufgabeSpeichernProvider.notifier).speichern(aufgabe);
    await c.read(aufgabenProvider.future);

    expect(repository.listed, ['a']);
  });

  test('speichern mit Fehler setzt AsyncError und liefert false', () async {
    const fehler = NetworkException('Kaputt');
    final c = container(FakeAufgabenRepository(error: fehler));

    final ok = await c
        .read(aufgabeSpeichernProvider.notifier)
        .speichern(aufgabe);

    expect(ok, isFalse);
    expect(c.read(aufgabeSpeichernProvider).error, fehler);
  });

  test('speichern mit id ruft aendern statt anlegen', () async {
    final repository = FakeAufgabenRepository();
    final c = container(repository);
    const bestehend = Aufgabe(
      id: 'x1',
      householdId: 'a',
      emoji: '🧹',
      titel: 'Fegen',
      art: Art.einmalig,
    );

    final ok = await c
        .read(aufgabeSpeichernProvider.notifier)
        .speichern(bestehend);

    expect(ok, isTrue);
    expect(repository.geaendert, [bestehend]);
    expect(repository.angelegt, isEmpty);
  });

  test('speichern ohne id ruft anlegen statt aendern', () async {
    final repository = FakeAufgabenRepository();
    final c = container(repository);

    await c.read(aufgabeSpeichernProvider.notifier).speichern(aufgabe);

    expect(repository.angelegt, [aufgabe]);
    expect(repository.geaendert, isEmpty);
  });

  test(
    'speichern mit id und Fehler setzt AsyncError und liefert false',
    () async {
      const fehler = NetworkException('Kaputt');
      final c = container(FakeAufgabenRepository(error: fehler));

      final ok = await c
          .read(aufgabeSpeichernProvider.notifier)
          .speichern(
            const Aufgabe(
              id: 'x1',
              householdId: 'a',
              emoji: '🧹',
              titel: 'Fegen',
              art: Art.einmalig,
            ),
          );

      expect(ok, isFalse);
      expect(c.read(aufgabeSpeichernProvider).error, fehler);
    },
  );

  test('loeschen gibt die id ans Repository und liefert true', () async {
    final repository = FakeAufgabenRepository();
    final c = container(repository);

    final ok = await c.read(aufgabeSpeichernProvider.notifier).loeschen('x1');

    expect(ok, isTrue);
    expect(repository.geloescht, ['x1']);
    expect(c.read(aufgabeSpeichernProvider).hasError, isFalse);
  });

  test('loeschen mit Fehler setzt AsyncError und liefert false', () async {
    const fehler = NetworkException('Kaputt');
    final repository = FakeAufgabenRepository(error: fehler);
    final c = container(repository);

    final ok = await c.read(aufgabeSpeichernProvider.notifier).loeschen('x1');

    expect(ok, isFalse);
    expect(c.read(aufgabeSpeichernProvider).error, fehler);
    expect(repository.geloescht, isEmpty);
  });

  group('Neuigkeiten', () {
    const bearbeitet = Aufgabe(
      id: 't1',
      householdId: 'a',
      emoji: '🧹',
      titel: 'Fegen',
      art: Art.einmalig,
    );
    const entwurf = (
      art: NeuigkeitArt.jetztWichtig,
      text: 'Wichtig',
      empfaenger: ['u1', 'u2'],
    );

    ProviderContainer mitNeuigkeiten(
      FakeAufgabenRepository aufgaben,
      FakeNeuigkeitenRepository news,
    ) {
      final c = ProviderContainer.test(
        overrides: [
          currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
          aufgabenRepositoryProvider.overrideWithValue(aufgaben),
          neuigkeitenRepositoryProvider.overrideWithValue(news),
        ],
      );
      c.listen(aufgabeSpeichernProvider, (_, _) {});
      return c;
    }

    test('Ändern legt die Neuigkeiten an', () async {
      final news = FakeNeuigkeitenRepository();
      final c = mitNeuigkeiten(FakeAufgabenRepository(), news);

      await c
          .read(aufgabeSpeichernProvider.notifier)
          .speichern(bearbeitet, neuigkeiten: [entwurf]);

      expect(news.angelegt, [
        ('a', NeuigkeitArt.jetztWichtig, 't1', 'Wichtig'),
      ]);
    });

    test(
      'Ändern reicht den Empfänger des Entwurfs unverändert weiter',
      () async {
        final news = FakeNeuigkeitenRepository();
        final c = mitNeuigkeiten(FakeAufgabenRepository(), news);

        await c
            .read(aufgabeSpeichernProvider.notifier)
            .speichern(bearbeitet, neuigkeiten: [entwurf]);

        expect(news.empfaenger, [
          ['u1', 'u2'],
        ]);
      },
    );

    test('Neu anlegen legt keine an', () async {
      final news = FakeNeuigkeitenRepository();
      final c = mitNeuigkeiten(FakeAufgabenRepository(), news);

      await c
          .read(aufgabeSpeichernProvider.notifier)
          .speichern(aufgabe, neuigkeiten: [entwurf]);

      expect(news.angelegt, isEmpty);
    });

    test('Speicherfehler legt keine an', () async {
      final news = FakeNeuigkeitenRepository();
      final c = mitNeuigkeiten(
        FakeAufgabenRepository(error: const NetworkException('weg')),
        news,
      );

      final ok = await c
          .read(aufgabeSpeichernProvider.notifier)
          .speichern(bearbeitet, neuigkeiten: [entwurf]);

      expect(ok, isFalse);
      expect(news.angelegt, isEmpty);
    });

    test('Fehler in der Glocke kippt das Speichern nicht', () async {
      final c = mitNeuigkeiten(
        FakeAufgabenRepository(),
        FakeNeuigkeitenRepository(error: const NetworkException('weg')),
      );

      final ok = await c
          .read(aufgabeSpeichernProvider.notifier)
          .speichern(bearbeitet, neuigkeiten: [entwurf]);

      expect(ok, isTrue);
    });
  });
}
