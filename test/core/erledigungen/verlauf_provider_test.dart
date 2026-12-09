import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_repository.dart';
import 'package:scrubbit/core/erledigungen/verlauf.dart';
import 'package:scrubbit/core/erledigungen/verlauf_provider.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/network/network.dart';

import '../household/fake_household_repository.dart';
import 'fake_erledigungen_repository.dart';

void main() {
  List<VerlaufEintrag> eintraege(int n) => [
    for (var i = 0; i < n; i++)
      VerlaufEintrag(
        art: VerlaufArt.erledigung,
        personen: const ['u1'],
        punkte: 1,
        zeit: DateTime.utc(2026, 1, 1).add(Duration(minutes: n - i)),
        aufgabeId: 't$i',
        titel: 'Aufgabe $i',
      ),
  ];

  ProviderContainer build(FakeErledigungenRepository repo) {
    final c = ProviderContainer.test(
      overrides: [
        currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
        erledigungenRepositoryProvider.overrideWithValue(repo),
      ],
    );
    c.listen(verlaufProvider, (_, _) {});
    return c;
  }

  test('verlaufProvider lädt zuerst 30 Einträge', () async {
    final repo = FakeErledigungenRepository(verlaufEintraege: eintraege(40));
    final c = build(repo);

    final liste = await c.read(verlaufProvider.future);

    expect(repo.verlaufLimits, [30]);
    expect(liste, hasLength(30));
  });

  test('mehrLaden ruft mit 60 auf', () async {
    final repo = FakeErledigungenRepository(verlaufEintraege: eintraege(70));
    final c = build(repo);
    await c.read(verlaufProvider.future);

    await c.read(verlaufProvider.notifier).mehrLaden();
    final liste = await c.read(verlaufProvider.future);

    expect(repo.verlaufLimits, [30, 60]);
    expect(liste, hasLength(60));
  });

  test('hatMehr ist true, wenn das Limit voll war', () async {
    final c = build(
      FakeErledigungenRepository(verlaufEintraege: eintraege(30)),
    );
    await c.read(verlaufProvider.future);

    expect(c.read(verlaufProvider.notifier).hatMehr, isTrue);
  });

  test('hatMehr ist false bei weniger Einträgen als das Limit', () async {
    final c = build(
      FakeErledigungenRepository(verlaufEintraege: eintraege(29)),
    );
    await c.read(verlaufProvider.future);

    expect(c.read(verlaufProvider.notifier).hatMehr, isFalse);
  });

  test('verlaufProvider: Fehler wird AsyncError', () async {
    const fehler = NetworkException('Kaputt');
    final c = build(FakeErledigungenRepository(error: fehler));

    await expectLater(c.read(verlaufProvider.future), throwsA(fehler));
    expect(c.read(verlaufProvider).error, fehler);
  });
}
