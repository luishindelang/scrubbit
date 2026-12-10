import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/app/app.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_repository.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/kategorien/kategorien_repository.dart';
import 'package:scrubbit/core/modus/modus_provider.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';
import 'package:scrubbit/features/uebersicht/data/statistik_repository.dart';
import 'package:scrubbit/features/uebersicht/domain/statistik.dart';

import '../../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../../core/erledigungen/fake_erledigungen_repository.dart';
import '../../../core/household/fake_household_repository.dart';
import '../../../core/kategorien/fake_kategorien_repository.dart';
import '../../../core/nutzer/fake_members_repository.dart';
import '../../../test_app.dart';
import '../application/fake_statistik_repository.dart';

void main() {
  final jetzt = DateTime(2026, 12, 9, 12);
  String tag(int vorTagen) {
    final d = DateTime(jetzt.year, jetzt.month, jetzt.day - vorTagen);
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  DateTime zeit(int vorTagen) =>
      DateTime(jetzt.year, jetzt.month, jetzt.day - vorTagen, 9);

  Map<String, dynamic> missed(
    String id,
    int vorTagen, {
    bool wichtig = false,
  }) => {
    'id': id,
    'aufgabe_id': 'a1',
    'tag': tag(vorTagen),
    'faellig': tag(vorTagen),
    'art': 'verpasst',
    'wichtig': wichtig,
    'punkte': 1,
  };

  Map<String, dynamic> verschoben(int vorTagen) => {
    'aufgabe_id': 'a1',
    'von': tag(vorTagen),
    'auf': tag(vorTagen - 1),
    'created_at': zeit(vorTagen).toIso8601String(),
  };

  Map<String, dynamic> spaet(int vorTagen) => {
    'aufgabe_id': 'a1',
    'wer': ['u2'],
    'erledigt_am': zeit(vorTagen).toIso8601String(),
    'geplant':
        '["${tag(vorTagen + 4)} 00:00:00+00","${tag(vorTagen + 3)} 00:00:00+00")',
  };

  // Bea (u2) bekommt Verpasst 2 (davon 1 wichtig), Verschoben 3, Zu spät 4,
  // Strafpunkte 5, alles innerhalb der Woche. Cem (u3) bleibt bei 0.
  final daten = StatistikRohdaten(
    erledigungen: [spaet(2), spaet(2), spaet(3), spaet(3)],
    missed: [missed('m1', 2, wichtig: true), missed('m2', 3)],
    strafen: [
      {
        'user_id': 'u2',
        'punkte': 5,
        'am': zeit(2).toIso8601String(),
        'missed_id': null,
        'aufgabe_id': null,
      },
    ],
    verschiebungen: [verschoben(2), verschoben(2), verschoben(3)],
  );

  final aufgaben = [
    const Aufgabe(
      id: 'a1',
      householdId: 'a',
      emoji: '🧹',
      titel: 'Fegen',
      art: Art.wiederkehrend,
      nutzer: ['u2'],
    ),
  ];

  Future<void> pump(
    WidgetTester tester, {
    StatistikRepository? repo,
    String ort = '/uebersicht/statistik',
    bool kind = false,
  }) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      await buildTestApp(
        initialLocation: ort,
        overrides: [
          currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
          uhrProvider.overrideWithValue(() => jetzt),
          aufgabenRepositoryProvider.overrideWithValue(
            FakeAufgabenRepository(aufgaben: aufgaben),
          ),
          membersRepositoryProvider.overrideWithValue(
            FakeMembersRepository(members: const [bea, cem]),
          ),
          kategorienRepositoryProvider.overrideWithValue(
            FakeKategorienRepository(),
          ),
          erledigungenRepositoryProvider.overrideWithValue(
            FakeErledigungenRepository(),
          ),
          statistikRepositoryProvider.overrideWithValue(
            repo ?? FakeStatistikRepository(daten: daten),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    if (kind) {
      await ProviderScope.containerOf(
        tester.element(find.byType(App)),
      ).read(modusProvider.notifier).sperren();
      await tester.pumpAndSettle();
    }
  }

  testWidgets('Statistik zeigt je Person Name, vier Zahlen und Strafpunkte', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Bea'), findsOneWidget);
    expect(find.text('Cem'), findsOneWidget);
    for (final kachel in [
      'Verpasst',
      'Verschoben',
      'Wichtige verpasst',
      'Zu spät',
    ]) {
      expect(find.text(kachel), findsNWidgets(2));
    }
    expect(find.text('2'), findsOneWidget); // Bea verpasst
    expect(find.text('3'), findsOneWidget); // Bea verschoben
    expect(find.text('1'), findsOneWidget); // Bea wichtig
    expect(find.text('4'), findsOneWidget); // Bea zu spät
    expect(find.text('0'), findsNWidgets(4)); // Cem
    expect(find.text('5 Strafpunkte'), findsOneWidget);
    expect(find.text('0 Strafpunkte'), findsOneWidget);
    expect(find.textContaining('-5'), findsNothing);
  });

  testWidgets('Wechsel von Woche auf Gesamt ändert die Zahlen', (tester) async {
    final alt = StatistikRohdaten(
      erledigungen: const [],
      missed: [missed('m1', 2), missed('m2', 40), missed('m3', 41)],
      strafen: const [],
      verschiebungen: const [],
    );
    await pump(tester, repo: FakeStatistikRepository(daten: alt));

    // Standard ist Woche: nur das Ereignis von vor 2 Tagen zählt.
    expect(find.text('1'), findsOneWidget);
    expect(find.text('3'), findsNothing);

    await tester.tap(find.text('Gesamt'));
    await tester.pumpAndSettle();

    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('Tipp auf eine Person öffnet die betroffenen Aufgaben', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Fegen'), findsNothing);

    await tester.tap(find.text('Bea'));
    await tester.pumpAndSettle();

    expect(find.text('Fegen'), findsWidgets);
  });

  testWidgets('Begriff „nach dem geplanten Zeitraum erledigt“ steht am Ende', (
    tester,
  ) async {
    await pump(tester);

    final begriff = find.textContaining('nach dem geplanten Zeitraum erledigt');
    expect(begriff, findsOneWidget);
    expect(
      tester.getTopLeft(begriff).dy,
      greaterThan(tester.getTopLeft(find.text('Bea')).dy),
    );
    expect(
      tester.getTopLeft(begriff).dy,
      greaterThan(tester.getTopLeft(find.text('Cem')).dy),
    );
  });

  testWidgets('Kinder-Modus wird auf die Übersicht umgeleitet', (tester) async {
    await pump(tester, kind: true);

    expect(find.text('Übersicht'), findsWidgets);
    expect(find.text('Zuverlässigkeit'), findsNothing);
  });

  testWidgets('Ladefehler zeigt Meldung und „Neu laden“', (tester) async {
    await pump(
      tester,
      repo: FakeStatistikRepository(error: const NetworkException('Kaputt')),
    );

    expect(
      find.text(
        'Keine Verbindung zum Server. Bitte Internet prüfen und erneut versuchen.',
      ),
      findsOneWidget,
    );
    expect(find.text('Neu laden'), findsOneWidget);
  });
}
