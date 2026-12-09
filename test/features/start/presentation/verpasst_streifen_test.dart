import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';
import 'package:scrubbit/core/punkte/punkte_repository.dart';
import 'package:scrubbit/features/start/presentation/verpasst_fenster.dart';

import '../../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../../core/household/fake_household_repository.dart';
import '../../../core/nutzer/fake_members_repository.dart';
import '../../../core/punkte/fake_punkte_repository.dart';
import '../../../test_app.dart';

void main() {
  // Mittwoch 23.07.2025
  Aufgabe einmalig(String id, int t) => Aufgabe(
    id: id,
    householdId: 'a',
    emoji: '🧹',
    titel: 'Aufgabe $id',
    art: Art.einmalig,
    tage: [
      DateTimeRange(start: DateTime(2025, 7, t), end: DateTime(2025, 7, t)),
    ],
  );

  Future<void> pumpStart(WidgetTester tester, List<Aufgabe> aufgaben) async {
    tester.view.physicalSize = const Size(1440, 960);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      await buildTestApp(
        overrides: [
          currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
          aufgabenRepositoryProvider.overrideWithValue(
            FakeAufgabenRepository(aufgaben: aufgaben),
          ),
          membersRepositoryProvider.overrideWithValue(FakeMembersRepository()),
          punkteRepositoryProvider.overrideWithValue(FakePunkteRepository()),
          uhrProvider.overrideWithValue(() => DateTime(2025, 7, 23, 10)),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Start ohne Verpasste zeigt keinen Streifen', (tester) async {
    await pumpStart(tester, [einmalig('1', 23)]);

    expect(find.textContaining('verpasste Aufgabe'), findsNothing);
  });

  testWidgets('Start mit zwei Verpassten zeigt 2 verpasste Aufgaben', (
    tester,
  ) async {
    await pumpStart(tester, [einmalig('1', 22), einmalig('2', 21)]);

    expect(find.text('2 verpasste Aufgaben'), findsOneWidget);
  });

  testWidgets('Start mit einer Verpassten zeigt 1 verpasste Aufgabe', (
    tester,
  ) async {
    await pumpStart(tester, [einmalig('1', 22)]);

    expect(find.text('1 verpasste Aufgabe'), findsOneWidget);
  });

  testWidgets('Tipp auf den Streifen öffnet das Verpasst-Fenster', (
    tester,
  ) async {
    await pumpStart(tester, [einmalig('1', 22), einmalig('2', 21)]);

    await tester.tap(find.text('2 verpasste Aufgaben'));
    await tester.pumpAndSettle();

    expect(find.byType(VerpasstFenster), findsOneWidget);
  });
}
