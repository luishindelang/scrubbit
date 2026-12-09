import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_provider.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/aufgaben/verschiebungen_repository.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/core/einstellungen/einstellungen.dart';
import 'package:scrubbit/core/einstellungen/einstellungen_repository.dart';
import 'package:scrubbit/core/erledigungen/erledigung.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_repository.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/storage/preferences_provider.dart';
import 'package:scrubbit/features/start/application/verpasst_provider.dart';

import '../../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../../core/aufgaben/fake_verschiebungen_repository.dart';
import '../../../core/einstellungen/fake_einstellungen_repository.dart';
import '../../../core/erledigungen/fake_erledigungen_repository.dart';
import '../../../core/household/fake_household_repository.dart';
import '../../../test_app.dart';

/// Lädt nie fertig.
class _LadendeEinstellungen extends FakeEinstellungenRepository {
  @override
  Future<Einstellungen> laden(String householdId) =>
      Completer<Einstellungen>().future;
}

void main() {
  // Mittwoch 23.07.2025, gestern Di 22.07.
  final unwichtig = Aufgabe(
    id: '1',
    householdId: 'a',
    emoji: '🧹',
    titel: 'Aufgabe 1',
    art: Art.einmalig,
    tage: [
      DateTimeRange(start: DateTime(2025, 7, 22), end: DateTime(2025, 7, 22)),
    ],
  );

  Future<ProviderContainer> baue(EinstellungenRepository einstellungen) async {
    final container = ProviderContainer.test(
      overrides: [
        preferencesProvider.overrideWithValue(await buildTestPrefs()),
        currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
        aufgabenRepositoryProvider.overrideWithValue(
          FakeAufgabenRepository(aufgaben: [unwichtig]),
        ),
        verschiebungenRepositoryProvider.overrideWithValue(
          FakeVerschiebungenRepository(),
        ),
        erledigungenRepositoryProvider.overrideWithValue(
          FakeErledigungenRepository(vorhanden: <Erledigung>[]),
        ),
        einstellungenRepositoryProvider.overrideWithValue(einstellungen),
        uhrProvider.overrideWithValue(() => DateTime(2025, 7, 23, 10)),
      ],
    );
    container.listen(verpassteProvider, (_, _) {});
    await container.read(aufgabenProvider.future);
    return container;
  }

  Future<void> warte() => Future<void>.delayed(Duration.zero);

  test('verpasste_wichtig aus: Aufgabe bleibt unwichtig', () async {
    final container = await baue(FakeEinstellungenRepository());
    await warte();

    expect(container.read(verpassteProvider)!.single.aufgabe.wichtig, isFalse);
  });

  test('verpasste_wichtig an: Aufgabe gilt als wichtig', () async {
    final container = await baue(
      FakeEinstellungenRepository(
        start: const Einstellungen(verpassteWichtig: true),
      ),
    );
    await warte();
    await warte();

    expect(container.read(verpassteProvider)!.single.aufgabe.wichtig, isTrue);
  });

  test('Einstellungen noch ladend: wie aus', () async {
    final container = await baue(_LadendeEinstellungen());
    await warte();

    expect(container.read(verpassteProvider)!.single.aufgabe.wichtig, isFalse);
  });
}
