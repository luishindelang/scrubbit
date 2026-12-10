import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_provider.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_repository.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/core/neuigkeiten/neuigkeit.dart';
import 'package:scrubbit/core/neuigkeiten/neuigkeiten_repository.dart';
import 'package:scrubbit/core/punkte/punkte_provider.dart';
import 'package:scrubbit/core/punkte/punkte_repository.dart';
import 'package:scrubbit/features/aufgaben/application/aufgabe_abhaken_controller.dart';

import '../../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../../core/erledigungen/fake_erledigungen_repository.dart';
import '../../../core/household/fake_household_repository.dart';
import '../../../core/neuigkeiten/fake_neuigkeiten_repository.dart';
import '../../../core/punkte/fake_punkte_repository.dart';

void main() {
  const aufgabe = Aufgabe(
    id: 't1',
    householdId: 'a',
    emoji: '🧹',
    titel: 'Fegen',
    art: Art.einmalig,
    notiz: 'alt',
  );
  final am = DateTime.utc(2025, 7, 23, 8);

  late FakeAufgabenRepository aufgabenRepo;
  late FakePunkteRepository punkteRepo;

  ProviderContainer container(FakeErledigungenRepository repo) {
    aufgabenRepo = FakeAufgabenRepository();
    punkteRepo = FakePunkteRepository();
    final c = ProviderContainer.test(
      overrides: [
        currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
        erledigungenRepositoryProvider.overrideWithValue(repo),
        aufgabenRepositoryProvider.overrideWithValue(aufgabenRepo),
        punkteRepositoryProvider.overrideWithValue(punkteRepo),
      ],
    );
    c.listen(aufgabeAbhakenControllerProvider, (_, _) {});
    c.listen(aufgabenProvider, (_, _) {});
    c.listen(punktestandProvider, (_, _) {});
    return c;
  }

  Future<bool> abhaken(ProviderContainer c, {String? notiz = 'heute'}) => c
      .read(aufgabeAbhakenControllerProvider.notifier)
      .abhaken(
        aufgabe: aufgabe,
        wer: const ['u1', 'u2'],
        punkte: 4,
        erledigtAm: am,
        notiz: notiz,
        geplant: DateTimeRange(
          start: DateTime(2025, 7, 23),
          end: DateTime(2025, 7, 23),
        ),
      );

  test('abhaken gibt die Erledigung ans Repository und liefert true', () async {
    final repo = FakeErledigungenRepository();
    final c = container(repo);

    final ok = await abhaken(c);

    expect(ok, isTrue);
    final e = repo.abgehakt.single;
    expect(e.householdId, 'a');
    expect(e.aufgabeId, 't1');
    expect(e.wer, ['u1', 'u2']);
    expect(e.punkte, 4);
    expect(e.erledigtAm, am);
    expect(e.notiz, 'heute');
    expect(e.geplant, isNotNull);
    expect(c.read(aufgabeAbhakenControllerProvider).hasError, isFalse);
  });

  test('abhaken lädt aufgabenProvider und punktestandProvider neu', () async {
    final c = container(FakeErledigungenRepository());
    await c.read(aufgabenProvider.future);
    await c.read(punktestandProvider.future);
    expect(aufgabenRepo.listed, ['a']);
    expect(punkteRepo.abgefragt, ['a']);

    await abhaken(c);
    await c.read(aufgabenProvider.future);
    await c.read(punktestandProvider.future);

    expect(aufgabenRepo.listed, ['a', 'a']);
    expect(punkteRepo.abgefragt, ['a', 'a']);
  });

  test('abhaken mit Fehler setzt AsyncError und liefert false', () async {
    const fehler = NetworkException('Kaputt');
    final c = container(FakeErledigungenRepository(error: fehler));

    final ok = await abhaken(c);

    expect(ok, isFalse);
    expect(c.read(aufgabeAbhakenControllerProvider).error, fehler);
  });

  test('abhaken mit Fehler lädt aufgabenProvider nicht neu', () async {
    final c = container(
      FakeErledigungenRepository(error: const NetworkException('Kaputt')),
    );
    await c.read(aufgabenProvider.future);

    await abhaken(c);
    await c.read(aufgabenProvider.future);

    expect(aufgabenRepo.listed, ['a']);
  });

  group('Neuigkeiten', () {
    const entwurf = (
      art: NeuigkeitArt.nichtMitgemacht,
      text: 'Ben fehlt',
      empfaenger: null,
    );

    Future<bool> mitNews(
      FakeErledigungenRepository repo,
      FakeNeuigkeitenRepository news,
    ) {
      final c = ProviderContainer.test(
        overrides: [
          currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
          erledigungenRepositoryProvider.overrideWithValue(repo),
          aufgabenRepositoryProvider.overrideWithValue(
            FakeAufgabenRepository(),
          ),
          punkteRepositoryProvider.overrideWithValue(FakePunkteRepository()),
          neuigkeitenRepositoryProvider.overrideWithValue(news),
        ],
      );
      c.listen(aufgabeAbhakenControllerProvider, (_, _) {});
      return c
          .read(aufgabeAbhakenControllerProvider.notifier)
          .abhaken(
            aufgabe: aufgabe,
            wer: const ['u1'],
            punkte: 2,
            erledigtAm: am,
            neuigkeiten: [entwurf],
          );
    }

    test('legt die Neuigkeiten nach dem Abhaken an', () async {
      final news = FakeNeuigkeitenRepository();

      await mitNews(FakeErledigungenRepository(), news);

      expect(news.angelegt, [
        ('a', NeuigkeitArt.nichtMitgemacht, 't1', 'Ben fehlt'),
      ]);
    });

    test('Abhakfehler legt keine an', () async {
      final news = FakeNeuigkeitenRepository();

      final ok = await mitNews(
        FakeErledigungenRepository(error: const NetworkException('weg')),
        news,
      );

      expect(ok, isFalse);
      expect(news.angelegt, isEmpty);
    });

    test('Fehler in der Glocke kippt das Abhaken nicht', () async {
      final ok = await mitNews(
        FakeErledigungenRepository(),
        FakeNeuigkeitenRepository(error: const NetworkException('weg')),
      );

      expect(ok, isTrue);
    });
  });
}
