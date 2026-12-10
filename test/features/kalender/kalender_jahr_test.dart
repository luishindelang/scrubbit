import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/aufgaben/verschiebungen_repository.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_repository.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/l10n/l10n.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';
import 'package:scrubbit/features/kalender/application/kalender_provider.dart';
import 'package:scrubbit/features/kalender/presentation/kalender_jahr.dart';

import '../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../core/aufgaben/fake_verschiebungen_repository.dart';
import '../../core/erledigungen/fake_erledigungen_repository.dart';
import '../../core/household/fake_household_repository.dart';
import '../../core/nutzer/fake_members_repository.dart';

// Mittwoch 23.07.2025.
Aufgabe _einmalig(
  String id,
  int tag, {
  List<String> nutzer = const [],
  bool wichtig = false,
}) => Aufgabe(
  id: id,
  householdId: 'a',
  emoji: '🧹',
  titel: id,
  art: Art.einmalig,
  nutzer: nutzer,
  wichtig: wichtig,
  tage: [
    DateTimeRange(start: DateTime(2025, 7, tag), end: DateTime(2025, 7, tag)),
  ],
);

final _taeglich = Aufgabe(
  id: 'd',
  householdId: 'a',
  emoji: '🧹',
  titel: 'd',
  art: Art.wiederkehrend,
  rhythmusAnzahl: 1,
  rhythmusEinheit: RhythmusEinheit.tage,
  beginnt: DateTime(2025, 7, 1),
  endet: Endet.datum,
  endetAm: DateTime(2025, 7, 3),
);

Future<ProviderContainer> _pump(
  WidgetTester tester,
  List<Aufgabe> aufgaben, {
  ValueChanged<DateTime>? onMonat,
}) async {
  tester.view.physicalSize = const Size(1200, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final c = ProviderContainer(
    overrides: [
      currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
      aufgabenRepositoryProvider.overrideWithValue(
        FakeAufgabenRepository(aufgaben: aufgaben),
      ),
      verschiebungenRepositoryProvider.overrideWithValue(
        FakeVerschiebungenRepository(),
      ),
      erledigungenRepositoryProvider.overrideWithValue(
        FakeErledigungenRepository(),
      ),
      membersRepositoryProvider.overrideWithValue(FakeMembersRepository()),
      uhrProvider.overrideWithValue(() => DateTime(2025, 7, 23, 10)),
    ],
  );
  addTearDown(c.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(child: KalenderJahr(onMonat: onMonat)),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return c;
}

Color? _fuellung(WidgetTester tester, String key) =>
    (tester.widget<Container>(find.byKey(ValueKey(key))).decoration
            as BoxDecoration?)
        ?.color;

void main() {
  testWidgets('zeigt das Jahr aus dem Kalender-Zustand', (tester) async {
    final c = await _pump(tester, [_einmalig('a', 5)]);
    expect(find.text('1 Aufgabe'), findsOneWidget);
    c.read(kalenderProvider.notifier)
      ..ansichtWaehlen(KalenderAnsicht.jahr)
      ..blaettern(1);
    await tester.pumpAndSettle();
    expect(find.text('1 Aufgabe'), findsNothing);
    expect(find.byKey(const ValueKey('tag-2026-7-5')), findsOneWidget);
  });

  testWidgets('wichtige Aufgabe macht den Tag neongelb', (tester) async {
    await _pump(tester, [_einmalig('a', 5, wichtig: true), _einmalig('b', 6)]);
    final gelb = Theme.of(
      tester.element(find.byType(KalenderJahr)),
    ).colorScheme.tertiaryContainer;
    expect(_fuellung(tester, 'tag-2025-7-5'), gelb);
    expect(_fuellung(tester, 'tag-2025-7-6'), isNot(gelb));
  });

  testWidgets('Punkt: Nutzerfarbe bei einer Person, sonst outline', (
    tester,
  ) async {
    await _pump(tester, [
      _einmalig('a', 5, nutzer: ['u2']),
      _einmalig('b', 6, nutzer: ['u1', 'u2']),
      _einmalig('c', 7),
    ]);
    final outline = Theme.of(
      tester.element(find.byType(KalenderJahr)),
    ).colorScheme.outline;
    expect(_fuellung(tester, 'punkt-2025-7-5-0'), const Color(0xFF4AC087));
    expect(_fuellung(tester, 'punkt-2025-7-6-0'), outline);
    expect(_fuellung(tester, 'punkt-2025-7-7-0'), outline);
  });

  testWidgets(
    'Nutzer-Filter blendet fremde aus, Aufgaben ohne Nutzer bleiben',
    (tester) async {
      final c = await _pump(tester, [
        _einmalig('a', 5, nutzer: ['u1']),
        _einmalig('b', 6, nutzer: ['u2']),
        _einmalig('c', 7),
      ]);
      expect(find.text('3 Aufgaben'), findsOneWidget);
      c.read(kalenderProvider.notifier).nutzerWaehlen('u1');
      await tester.pumpAndSettle();
      expect(find.text('2 Aufgaben'), findsOneWidget);
    },
  );

  testWidgets('Tägliche aus: tägliche Aufgaben zählen nicht', (tester) async {
    final c = await _pump(tester, [_taeglich, _einmalig('a', 5)]);
    expect(find.text('4 Aufgaben'), findsOneWidget);
    c.read(kalenderProvider.notifier).taeglichUmschalten();
    await tester.pumpAndSettle();
    expect(find.text('1 Aufgabe'), findsOneWidget);
  });

  testWidgets('Monat antippen ruft onMonat', (tester) async {
    DateTime? gemeldet;
    await _pump(tester, const [], onMonat: (m) => gemeldet = m);
    await tester.tap(find.text('Juli'));
    expect(gemeldet, DateTime(2025, 7));
  });
}
