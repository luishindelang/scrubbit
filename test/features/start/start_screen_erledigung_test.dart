import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/app/router/routes.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/core/erledigungen/erledigung.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_provider.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_repository.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';
import 'package:scrubbit/core/punkte/punkte_repository.dart';

import '../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../core/erledigungen/fake_erledigungen_repository.dart';
import '../../core/household/fake_household_repository.dart';
import '../../core/nutzer/fake_members_repository.dart';
import '../../core/punkte/fake_punkte_repository.dart';
import '../../test_app.dart';

void main() {
  final heute = DateTime(2025, 7, 23);
  final aufgaben = [
    for (final (id, titel) in [('t1', 'Fegen'), ('t2', 'Kochen')])
      Aufgabe(
        id: id,
        householdId: 'a',
        emoji: '🧹',
        titel: titel,
        art: Art.einmalig,
        tage: [DateTimeRange(start: heute, end: heute)],
      ),
  ];
  final fegenErledigt = Erledigung(
    householdId: 'a',
    aufgabeId: 't1',
    wer: const ['u1'],
    erledigtAm: DateTime.utc(2025, 7, 23, 8),
    punkte: 1,
  );

  Future<FakeErledigungenRepository> pumpStart(
    WidgetTester tester,
    List<Erledigung> vorhanden,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = FakeErledigungenRepository(vorhanden: vorhanden);
    await tester.pumpWidget(
      await buildTestApp(
        initialLocation: AppRoute.home.path,
        overrides: [
          currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
          aufgabenRepositoryProvider.overrideWithValue(
            FakeAufgabenRepository(aufgaben: aufgaben),
          ),
          erledigungenRepositoryProvider.overrideWithValue(repo),
          membersRepositoryProvider.overrideWithValue(FakeMembersRepository()),
          punkteRepositoryProvider.overrideWithValue(FakePunkteRepository()),
          uhrProvider.overrideWithValue(() => DateTime(2025, 7, 23, 10)),
        ],
      ),
    );
    await tester.pumpAndSettle();
    return repo;
  }

  testWidgets('erledigte Aufgabe ist nicht auf dem Start', (tester) async {
    await pumpStart(tester, [fegenErledigt]);

    expect(find.text('Fegen'), findsNothing);
    expect(find.text('Kochen'), findsOneWidget);
  });

  testWidgets('Karte verschwindet, sobald die Erledigung geladen wird', (
    tester,
  ) async {
    final repo = await pumpStart(tester, <Erledigung>[]);
    expect(find.text('Fegen'), findsOneWidget);

    repo.vorhanden.add(fegenErledigt);
    ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    ).invalidate(erledigungenProvider);
    await tester.pumpAndSettle();

    expect(find.text('Fegen'), findsNothing);
    expect(find.text('Kochen'), findsOneWidget);
  });
}
