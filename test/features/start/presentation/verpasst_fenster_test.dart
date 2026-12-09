import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/aufgaben/termin.dart';
import 'package:scrubbit/core/aufgaben/verschiebungen_repository.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/core/einstellungen/einstellungen.dart';
import 'package:scrubbit/core/einstellungen/einstellungen_repository.dart';
import 'package:scrubbit/core/erledigungen/erledigung.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_provider.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_repository.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/l10n/l10n.dart';
import 'package:scrubbit/core/modus/modus_provider.dart';
import 'package:scrubbit/core/storage/preferences_provider.dart';
import 'package:scrubbit/features/start/presentation/verpasst_fenster.dart';

import '../../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../../core/aufgaben/fake_verschiebungen_repository.dart';
import '../../../core/einstellungen/fake_einstellungen_repository.dart';
import '../../../core/erledigungen/fake_erledigungen_repository.dart';
import '../../../core/household/fake_household_repository.dart';
import '../../../test_app.dart';

void main() {
  // Mittwoch 23.07.2025; gestern Di 22.07.; Sa 19.07.
  DateTimeRange tag(int t) =>
      DateTimeRange(start: DateTime(2025, 7, t), end: DateTime(2025, 7, t));

  Aufgabe einmalig(String id, int t, {bool wichtig = false, int punkte = 3}) =>
      Aufgabe(
        id: id,
        householdId: 'a',
        emoji: '🧹',
        titel: 'Aufgabe $id',
        art: Art.einmalig,
        wichtig: wichtig,
        punkte: punkte,
        tage: [tag(t)],
      );

  late FakeErledigungenRepository erledigungen;
  late List<(Aufgabe, Termin)> geoeffnet;
  late List<(Aufgabe, Termin)> verschoben;

  Future<void> oeffne(
    WidgetTester tester,
    List<Aufgabe> aufgaben, {
    bool kind = false,
    Size groesse = const Size(800, 1600),
    Einstellungen einstellungen = const Einstellungen(),
  }) async {
    tester.view.physicalSize = groesse;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    erledigungen = FakeErledigungenRepository(vorhanden: <Erledigung>[]);
    geoeffnet = [];
    verschoben = [];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesProvider.overrideWithValue(await buildTestPrefs()),
          currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
          aufgabenRepositoryProvider.overrideWithValue(
            FakeAufgabenRepository(aufgaben: aufgaben),
          ),
          verschiebungenRepositoryProvider.overrideWithValue(
            FakeVerschiebungenRepository(),
          ),
          erledigungenRepositoryProvider.overrideWithValue(erledigungen),
          einstellungenRepositoryProvider.overrideWithValue(
            FakeEinstellungenRepository(start: einstellungen),
          ),
          uhrProvider.overrideWithValue(() => DateTime(2025, 7, 23, 10)),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('de'),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showVerpasst(
                context,
                aufgabeOeffnen: (_, a, t) async => geoeffnet.add((a, t)),
                verschieben: (_, a, t) async {
                  verschoben.add((a, t));
                  return true;
                },
              ),
              child: const Text('auf'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    if (kind) {
      await ProviderScope.containerOf(
        tester.element(find.byType(TextButton)),
      ).read(modusProvider.notifier).sperren();
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('auf'));
    await tester.pumpAndSettle();
  }

  testWidgets('Handy 390 px: lange Titel laufen nicht über', (tester) async {
    await oeffne(tester, [
      Aufgabe(
        id: '1',
        householdId: 'a',
        emoji: '🧹',
        titel: 'Sehr langer Titel einer wichtigen Aufgabe im Haushalt',
        art: Art.einmalig,
        wichtig: true,
        tage: [tag(22)],
      ),
    ], groesse: const Size(390, 844));

    expect(tester.takeException(), isNull);
    expect(find.text('Geschafft!'), findsOneWidget);
    expect(
      tester.getSize(find.byType(VerpasstFenster)).width,
      greaterThan(330),
    );
  });

  testWidgets('Titel nennt die Anzahl', (tester) async {
    await oeffne(tester, [einmalig('1', 22), einmalig('2', 21)]);

    expect(find.text('2 verpasste Aufgaben'), findsOneWidget);
  });

  testWidgets('Titel bei einer Aufgabe steht im Singular', (tester) async {
    await oeffne(tester, [einmalig('1', 22)]);

    expect(find.text('1 verpasste Aufgabe'), findsOneWidget);
  });

  testWidgets('wichtige Aufgabe zeigt −3, normale nicht', (tester) async {
    await oeffne(tester, [einmalig('1', 22, wichtig: true), einmalig('2', 21)]);

    expect(find.text('−3'), findsOneWidget);
  });

  testWidgets('verpasste_wichtig an: unwichtige Aufgabe zeigt −3', (
    tester,
  ) async {
    await oeffne(tester, [
      einmalig('1', 22),
    ], einstellungen: const Einstellungen(verpassteWichtig: true));

    expect(find.text('−3'), findsOneWidget);
  });

  testWidgets('verpasste_wichtig aus: unwichtige Aufgabe zeigt kein −3', (
    tester,
  ) async {
    await oeffne(tester, [einmalig('1', 22)]);

    expect(find.text('−3'), findsNothing);
  });

  testWidgets('gestern fällige Aufgabe zeigt Gestern fällig', (tester) async {
    await oeffne(tester, [einmalig('1', 22)]);

    expect(find.text('Gestern fällig'), findsOneWidget);
  });

  testWidgets('ältere Aufgabe zeigt den Wochentag', (tester) async {
    await oeffne(tester, [einmalig('1', 19)]);

    expect(find.text('War Samstag fällig'), findsOneWidget);
  });

  testWidgets('Geschafft! ruft aufgabeOeffnen mit verpasstem Termin', (
    tester,
  ) async {
    await oeffne(tester, [einmalig('1', 22)]);

    await tester.tap(find.text('Geschafft!'));
    await tester.pumpAndSettle();

    expect(geoeffnet, hasLength(1));
    expect(geoeffnet.single.$1.id, '1');
    expect(geoeffnet.single.$2.verpasst, isTrue);
  });

  testWidgets('Tipp auf die Zeile ruft aufgabeOeffnen', (tester) async {
    await oeffne(tester, [einmalig('1', 22)]);

    await tester.tap(find.text('Aufgabe 1'));
    await tester.pumpAndSettle();

    expect(geoeffnet.single.$2.verpasst, isTrue);
  });

  testWidgets('Verschieben ruft den Callback mit Aufgabe und Termin', (
    tester,
  ) async {
    await oeffne(tester, [einmalig('1', 22)]);

    await tester.tap(find.text('Verschieben'));
    await tester.pumpAndSettle();

    expect(verschoben.single.$1.id, '1');
    expect(verschoben.single.$2.verpasst, isTrue);
  });

  testWidgets('Kinder-Modus zeigt keinen Verschieben-Knopf', (tester) async {
    await oeffne(tester, [einmalig('1', 22)], kind: true);

    expect(find.text('Verschieben'), findsNothing);
    expect(find.text('Geschafft!'), findsOneWidget);
  });

  testWidgets('erledigte Aufgabe verschwindet, die andere bleibt', (
    tester,
  ) async {
    await oeffne(tester, [einmalig('1', 22), einmalig('2', 21)]);

    erledigungen.vorhanden.add(
      Erledigung(
        householdId: 'a',
        aufgabeId: '1',
        wer: const ['u1'],
        erledigtAm: DateTime.utc(2025, 7, 23, 8),
        punkte: 1,
        geplant: tag(22),
      ),
    );
    ProviderScope.containerOf(
      tester.element(find.byType(VerpasstFenster)),
    ).invalidate(erledigungenProvider);
    await tester.pumpAndSettle();

    expect(find.text('Aufgabe 1'), findsNothing);
    expect(find.text('Aufgabe 2'), findsOneWidget);
    expect(find.text('1 verpasste Aufgabe'), findsOneWidget);
  });

  testWidgets('Fenster schließt sich, wenn die Liste leer wird', (
    tester,
  ) async {
    await oeffne(tester, [einmalig('1', 22)]);

    erledigungen.vorhanden.add(
      Erledigung(
        householdId: 'a',
        aufgabeId: '1',
        wer: const ['u1'],
        erledigtAm: DateTime.utc(2025, 7, 23, 8),
        punkte: 1,
        geplant: tag(22),
      ),
    );
    ProviderScope.containerOf(
      tester.element(find.byType(VerpasstFenster)),
    ).invalidate(erledigungenProvider);
    await tester.pumpAndSettle();

    expect(find.byType(VerpasstFenster), findsNothing);
  });
}
